import 'package:finora_core/src/money/currency.dart';
import 'package:finora_core/src/money/money.dart';
import 'package:finora_core/src/validation/validation_error.dart';

/// Pure validation rules shared by forms across features. Each returns the
/// first violated rule or `null` when the input is acceptable.
abstract final class InputValidators {
  static final _emailPattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static const minPasswordLength = 8;

  static ValidationError? required(String? value, {int? maxLength}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return ValidationError.required;
    if (maxLength != null && text.length > maxLength) {
      return ValidationError.tooLong;
    }
    return null;
  }

  static ValidationError? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return ValidationError.required;
    if (!_emailPattern.hasMatch(text)) return ValidationError.invalidEmail;
    return null;
  }

  /// At least [minPasswordLength] characters with one letter and one digit.
  /// Deliberately not a composition-rule maze; length is what matters most.
  static ValidationError? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return ValidationError.required;
    if (text.length < minPasswordLength) {
      return ValidationError.passwordTooShort;
    }
    final hasLetter = text.contains(RegExp('[A-Za-z]'));
    final hasDigit = text.contains(RegExp(r'\d'));
    if (!hasLetter || !hasDigit) {
      return ValidationError.passwordNeedsLetterAndDigit;
    }
    return null;
  }

  static ValidationError? confirmPassword(String? password, String? confirm) {
    if ((confirm ?? '').isEmpty) return ValidationError.required;
    if (password != confirm) return ValidationError.passwordsDoNotMatch;
    return null;
  }

  /// Parses an amount in [currency]; positive amounts only by default.
  static ValidationError? amount(
    String? value, {
    required Currency currency,
    bool allowZero = false,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return ValidationError.required;
    final money = Money.tryParse(text, currency);
    if (money == null) return ValidationError.invalidAmount;
    if (money.isNegative || (money.isZero && !allowZero)) {
      return ValidationError.amountNotPositive;
    }
    return null;
  }

  static ValidationError? futureDate(DateTime? value, {required DateTime now}) {
    if (value == null) return ValidationError.required;
    final today = DateTime(now.year, now.month, now.day);
    if (!value.isAfter(today)) return ValidationError.dateNotInFuture;
    return null;
  }
}
