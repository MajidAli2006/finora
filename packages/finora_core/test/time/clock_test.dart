import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('Clock', () {
    test('SystemClock reports the wall clock', () {
      final before = DateTime.now();
      final observed = const SystemClock().now();
      final after = DateTime.now();
      expect(observed.isBefore(before), isFalse);
      expect(observed.isAfter(after), isFalse);
    });

    test('FixedClock never moves, so time-based rules are repeatable', () {
      final instant = DateTime(2026, 3, 1, 9, 30);
      final clock = FixedClock(instant);
      expect(clock.now(), instant);
      expect(clock.now(), instant);
    });
  });
}
