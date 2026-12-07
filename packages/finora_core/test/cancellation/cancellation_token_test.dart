import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('CancellationToken', () {
    test('starts uncancelled with whenCancelled pending', () async {
      final token = CancellationToken();
      expect(token.isCancelled, isFalse);

      var completed = false;
      unawaited(token.whenCancelled.then((_) => completed = true));
      await pumpEventQueue();
      expect(completed, isFalse);
    });

    test('cancel sets isCancelled and completes whenCancelled', () async {
      final token = CancellationToken();
      final cancelled = token.whenCancelled;

      token.cancel();

      expect(token.isCancelled, isTrue);
      await expectLater(cancelled, completes);
    });

    test('whenCancelled is the same future before and after cancel', () async {
      final token = CancellationToken();
      final before = token.whenCancelled;
      token.cancel();
      final after = token.whenCancelled;

      expect(identical(before, after), isTrue);
      await expectLater(after, completes);
    });

    test('cancelling twice is harmless and notifies listeners once', () async {
      final token = CancellationToken();
      var notifications = 0;
      unawaited(token.whenCancelled.then((_) => notifications++));

      token
        ..cancel()
        ..cancel();
      await pumpEventQueue();

      expect(token.isCancelled, isTrue);
      expect(notifications, 1);
    });
  });
}
