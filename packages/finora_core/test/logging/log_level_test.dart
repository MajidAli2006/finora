import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('LogLevel', () {
    test('orders from debug up to none, which silences everything', () {
      final sorted = [...LogLevel.values]..sort();
      expect(sorted, [
        LogLevel.debug,
        LogLevel.info,
        LogLevel.warning,
        LogLevel.error,
        LogLevel.none,
      ]);
    });

    test('>= is reflexive and follows the severity order', () {
      expect(LogLevel.warning >= LogLevel.warning, isTrue);
      expect(LogLevel.error >= LogLevel.debug, isTrue);
      expect(LogLevel.debug >= LogLevel.info, isFalse);
      expect(LogLevel.none >= LogLevel.error, isTrue);
    });
  });
}
