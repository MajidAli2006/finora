import 'package:dio/dio.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_adapter.dart';

final class _FakeTokens implements AuthTokenStore, TokenRefresher {
  _FakeTokens({this.token, this.refreshedToken});
  String? token;
  String? refreshedToken;
  int refreshCalls = 0;

  @override
  Future<String?> readAccessToken() async => token;

  @override
  Future<String?> refreshAccessToken() async {
    refreshCalls++;
    token = refreshedToken;
    return refreshedToken;
  }
}

void main() {
  Dio build(
    ScriptedAdapter adapter,
    _FakeTokens tokens, {
    void Function()? onExpired,
  }) {
    final dio = dioWith(adapter);
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStore: tokens,
        refreshCoordinator: TokenRefreshCoordinator(
          refresher: tokens,
          onSessionExpired: onExpired,
        ),
      ),
    );
    return dio;
  }

  test('adds a bearer token when one is stored', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(200, {})]);
    await build(adapter, _FakeTokens(token: 'abc')).get<Object?>('/me');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer abc');
  });

  test(
    'sends no Authorization header without a token or when skipped',
    () async {
      final adapter = ScriptedAdapter([
        const ScriptedResponse(200, {}),
        const ScriptedResponse(200, {}),
      ]);
      final dio = build(adapter, _FakeTokens(token: 'abc'));
      await dio.get<Object?>(
        '/login',
        options: Options(extra: {AuthInterceptor.skipAuthKey: true}),
      );
      expect(
        adapter.requests.last.headers.containsKey('Authorization'),
        isFalse,
      );
      final adapter2 = ScriptedAdapter([const ScriptedResponse(200, {})]);
      await build(adapter2, _FakeTokens()).get<Object?>('/public');
      expect(
        adapter2.requests.single.headers.containsKey('Authorization'),
        isFalse,
      );
    },
  );

  test(
    'on 401 refreshes once and replays the request with the new token',
    () async {
      final adapter = ScriptedAdapter([
        const ScriptedResponse(401),
        const ScriptedResponse(200, {'ok': 1}),
      ]);
      final tokens = _FakeTokens(token: 'old', refreshedToken: 'new');
      final response = await build(adapter, tokens).get<Object?>('/me');
      expect(response.data, {'ok': 1});
      expect(tokens.refreshCalls, 1);
      expect(adapter.sentHeaders.first['Authorization'], 'Bearer old');
      expect(adapter.sentHeaders.last['Authorization'], 'Bearer new');
    },
  );

  test('a second 401 after refresh is not retried again', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(401),
      const ScriptedResponse(401),
    ]);
    final tokens = _FakeTokens(token: 'old', refreshedToken: 'new');
    await expectLater(
      build(adapter, tokens).get<Object?>('/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(adapter.callCount, 2);
    expect(tokens.refreshCalls, 1);
  });

  test(
    'when refresh fails the 401 propagates and the session is reported expired',
    () async {
      final adapter = ScriptedAdapter([const ScriptedResponse(401)]);
      var expired = false;
      final tokens = _FakeTokens(token: 'old');
      await expectLater(
        build(
          adapter,
          tokens,
          onExpired: () => expired = true,
        ).get<Object?>('/me'),
        throwsA(isA<DioException>()),
      );
      expect(expired, isTrue);
      expect(adapter.callCount, 1);
    },
  );

  test('non-401 errors pass through untouched', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(500)]);
    final tokens = _FakeTokens(token: 'abc', refreshedToken: 'new');
    await expectLater(
      build(adapter, tokens).get<Object?>('/me'),
      throwsA(isA<DioException>()),
    );
    expect(tokens.refreshCalls, 0);
  });
}
