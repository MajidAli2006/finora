import 'dart:async';

import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

final class _ControlledRefresher implements TokenRefresher {
  final completer = Completer<String?>();
  int calls = 0;

  @override
  Future<String?> refreshAccessToken() {
    calls++;
    return completer.future;
  }
}

final class _ThrowingRefresher implements TokenRefresher {
  @override
  Future<String?> refreshAccessToken() async =>
      throw StateError('network down');
}

void main() {
  test('concurrent callers share a single in-flight refresh', () async {
    final refresher = _ControlledRefresher();
    final coordinator = TokenRefreshCoordinator(refresher: refresher);

    final first = coordinator.refresh();
    final second = coordinator.refresh();
    expect(coordinator.isRefreshing, isTrue);
    expect(refresher.calls, 1);

    refresher.completer.complete('fresh');
    expect(await first, 'fresh');
    expect(await second, 'fresh');
    expect(coordinator.isRefreshing, isFalse);
  });

  test('a later refresh after completion starts a new call', () async {
    final refresher = _ControlledRefresher();
    final coordinator = TokenRefreshCoordinator(refresher: refresher);
    refresher.completer.complete('a');
    await coordinator.refresh();
    await coordinator.refresh();
    expect(refresher.calls, 2);
  });

  test(
    'null token or a thrown error reports session expiry and yields null',
    () async {
      var expiries = 0;
      final nullRefresher = _ControlledRefresher()..completer.complete(null);
      final a = TokenRefreshCoordinator(
        refresher: nullRefresher,
        onSessionExpired: () => expiries++,
      );
      expect(await a.refresh(), isNull);

      final b = TokenRefreshCoordinator(
        refresher: _ThrowingRefresher(),
        onSessionExpired: () => expiries++,
      );
      expect(await b.refresh(), isNull);
      expect(b.isRefreshing, isFalse);
      expect(expiries, 2);
    },
  );
}
