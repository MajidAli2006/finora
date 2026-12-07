import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_adapter.dart';

void main() {
  test('getObject returns the decoded JSON object', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, {'id': 'a1', 'balance': 100}),
    ]);
    final client = DioApiClient(dioWith(adapter));
    final result = await client.getObject(
      '/accounts/a1',
      query: {'expand': 'true'},
    );
    expect(result, {'id': 'a1', 'balance': 100});
    expect(adapter.requests.single.uri.queryParameters['expand'], 'true');
  });

  test('getList returns a typed list of objects', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, [
        {'id': 'a'},
        {'id': 'b'},
      ]),
    ]);
    final result = await DioApiClient(dioWith(adapter)).getList('/accounts');
    expect(result.map((e) => e['id']), ['a', 'b']);
  });

  test('a body of the wrong shape is a ResponseParsingException', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, [1, 2]),
    ]);
    expect(
      () => DioApiClient(dioWith(adapter)).getObject('/x'),
      throwsA(isA<ResponseParsingException>()),
    );
    final adapter2 = ScriptedAdapter([
      const ScriptedResponse(200, {'a': 1}),
    ]);
    expect(
      () => DioApiClient(dioWith(adapter2)).getList('/x'),
      throwsA(isA<ResponseParsingException>()),
    );
  });

  test('non-2xx responses surface as HttpStatusException', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(500, {'error': 'boom'}),
    ]);
    await expectLater(
      DioApiClient(dioWith(adapter)).post('/transfer', body: {'amount': 1}),
      throwsA(
        isA<HttpStatusException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('post, put, patch send the body and delete returns nothing', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(201, {'ok': true}),
      const ScriptedResponse(200, {'ok': true}),
      const ScriptedResponse(200, {'ok': true}),
      const ScriptedResponse(204),
    ]);
    final client = DioApiClient(dioWith(adapter));
    await client.post('/g', body: {'n': 1});
    await client.put('/g/1', body: {'n': 2});
    await client.patch('/g/1', body: {'n': 3});
    await client.delete('/g/1');
    expect(adapter.requests.map((r) => r.method), [
      'POST',
      'PUT',
      'PATCH',
      'DELETE',
    ]);
    expect(adapter.requests.first.data, {'n': 1});
  });

  test('a cancelled request throws RequestCancelledException', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(200, {})]);
    final token = CancellationToken()..cancel();
    await expectLater(
      DioApiClient(dioWith(adapter)).getObject('/slow', cancelToken: token),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('cancelling the token mid-flight aborts the request', () async {
    final adapter = ScriptedAdapter([const ScriptedPending()]);
    final token = CancellationToken();
    final request = DioApiClient(
      dioWith(adapter),
    ).getObject('/slow', cancelToken: token);
    await pumpEventQueue();
    expect(adapter.callCount, 1, reason: 'the request reached the adapter');

    token.cancel();
    await expectLater(
      request,
      throwsA(
        isA<RequestCancelledException>().having(
          (e) => e.toFailure(),
          'failure',
          isA<CancelledFailure>(),
        ),
      ),
    );
  });

  test('a token that is never cancelled does not affect the request', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, {'ok': true}),
    ]);
    final result = await DioApiClient(
      dioWith(adapter),
    ).getObject('/fast', cancelToken: CancellationToken());
    expect(result, {'ok': true});
  });
}
