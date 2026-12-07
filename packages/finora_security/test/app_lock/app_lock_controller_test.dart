import 'package:finora_core/finora_core.dart';
import 'package:finora_security/finora_security.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration by) => current = current.add(by);
}

void main() {
  late _MutableClock clock;
  late AppLockController controller;

  setUp(() {
    clock = _MutableClock(DateTime.utc(2026));
    controller = AppLockController(
      clock: clock,
      policy: const AppLockPolicy(lockAfterBackground: Duration(seconds: 20)),
      enabled: true,
    );
  });

  test('locks after being backgrounded longer than the policy allows', () {
    controller.onBackgrounded();
    clock.advance(const Duration(seconds: 21));
    expect(controller.onForegrounded(), isTrue);
    expect(controller.isLocked, isTrue);
  });

  test('does not lock for a brief background trip', () {
    controller.onBackgrounded();
    clock.advance(const Duration(seconds: 5));
    expect(controller.onForegrounded(), isFalse);
  });

  test('never locks when disabled, and disabling clears an existing lock', () {
    controller.lockNow();
    expect(controller.isLocked, isTrue);
    controller.setEnabled(enabled: false);
    expect(controller.isLocked, isFalse);
    controller.onBackgrounded();
    clock.advance(const Duration(hours: 1));
    expect(controller.onForegrounded(), isFalse);
  });

  test('lockNow has no effect while disabled', () {
    final disabled = AppLockController(clock: clock)..lockNow();
    expect(disabled.isLocked, isFalse);
  });

  test(
    'unlock clears the lock and foregrounding without a background stamp '
    'keeps state',
    () {
      controller
        ..lockNow()
        ..unlock();
      expect(controller.isLocked, isFalse);
      expect(controller.onForegrounded(), isFalse);
    },
  );
}
