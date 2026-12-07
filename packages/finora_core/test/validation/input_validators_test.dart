import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  group('email', () {
    test('accepts ordinary addresses', () {
      expect(InputValidators.email('ada@finora.app'), isNull);
      expect(InputValidators.email('first.last+tag@sub.example.co.uk'), isNull);
    });

    test('rejects empty and malformed input', () {
      expect(InputValidators.email(''), ValidationError.required);
      expect(InputValidators.email('   '), ValidationError.required);
      expect(InputValidators.email('nope'), ValidationError.invalidEmail);
      expect(InputValidators.email('a@b'), ValidationError.invalidEmail);
      expect(InputValidators.email('a@@b.com'), ValidationError.invalidEmail);
    });
  });

  group('password', () {
    test('requires eight characters with a letter and a digit', () {
      expect(InputValidators.password('Demo1234'), isNull);
      expect(InputValidators.password(''), ValidationError.required);
      expect(
        InputValidators.password('Short1'),
        ValidationError.passwordTooShort,
      );
      expect(
        InputValidators.password('lettersonly'),
        ValidationError.passwordNeedsLetterAndDigit,
      );
      expect(
        InputValidators.password('12345678'),
        ValidationError.passwordNeedsLetterAndDigit,
      );
    });

    test('confirmPassword must match', () {
      expect(InputValidators.confirmPassword('a1b2c3d4', 'a1b2c3d4'), isNull);
      expect(
        InputValidators.confirmPassword('a1b2c3d4', ''),
        ValidationError.required,
      );
      expect(
        InputValidators.confirmPassword('a1b2c3d4', 'x'),
        ValidationError.passwordsDoNotMatch,
      );
    });
  });

  group('amount', () {
    test('accepts positive parseable amounts', () {
      expect(InputValidators.amount('12.50', currency: Currency.gbp), isNull);
    });

    test('rejects empty, malformed, zero and negative amounts', () {
      expect(
        InputValidators.amount('', currency: Currency.gbp),
        ValidationError.required,
      );
      expect(
        InputValidators.amount('x', currency: Currency.gbp),
        ValidationError.invalidAmount,
      );
      expect(
        InputValidators.amount('0', currency: Currency.gbp),
        ValidationError.amountNotPositive,
      );
      expect(
        InputValidators.amount('-1', currency: Currency.gbp),
        ValidationError.amountNotPositive,
      );
    });

    test('allows zero when asked', () {
      expect(
        InputValidators.amount('0', currency: Currency.gbp, allowZero: true),
        isNull,
      );
    });
  });

  group('required and futureDate', () {
    test('required trims whitespace and enforces max length', () {
      expect(InputValidators.required('  x '), isNull);
      expect(InputValidators.required('  '), ValidationError.required);
      expect(
        InputValidators.required('abcd', maxLength: 3),
        ValidationError.tooLong,
      );
    });

    test('futureDate must be strictly after today', () {
      final now = DateTime(2026, 6, 15, 12);
      expect(
        InputValidators.futureDate(null, now: now),
        ValidationError.required,
      );
      expect(
        InputValidators.futureDate(DateTime(2026, 6, 15), now: now),
        ValidationError.dateNotInFuture,
      );
      expect(
        InputValidators.futureDate(DateTime(2026, 6, 16), now: now),
        isNull,
      );
    });
  });
}
