import 'package:finora_core/src/money/currency.dart';
import 'package:meta/meta.dart';

/// Thrown when combining amounts in different currencies.
final class CurrencyMismatchException implements Exception {
  const CurrencyMismatchException(this.left, this.right);

  final Currency left;
  final Currency right;

  @override
  String toString() =>
      'CurrencyMismatchException: cannot combine $left with $right';
}

/// Monetary amount stored as an integer number of minor units.
///
/// Doubles are never used for arithmetic: 0.1 + 0.2 is not 0.3 in binary
/// floating point, and a finance app that drifts by a penny loses trust.
/// Percentages and allocations round half away from zero, with any remainder
/// distributed deterministically in [allocate].
@immutable
final class Money implements Comparable<Money> {
  const Money({required this.minorUnits, required this.currency});

  const Money.zero(this.currency) : minorUnits = 0;

  /// Builds an amount from a major-unit value, e.g. `Money.fromMajor(12.34)`.
  /// Rounds to the nearest minor unit; only intended for literal test data and
  /// user input that has already been validated.
  factory Money.fromMajor(num major, Currency currency) {
    return Money(
      minorUnits: (major * currency.minorUnitsPerMajor).round(),
      currency: currency,
    );
  }

  /// Parses user input such as `"1,234.50"` or `"-12"`. Returns `null` when
  /// the text is not a valid decimal amount for [currency].
  static Money? tryParse(String input, Currency currency) {
    final cleaned = input
        .replaceAll(currency.symbol, '')
        .replaceAll(RegExp(r'[,\s]'), '');
    if (cleaned.isEmpty) return null;
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d*))?$').firstMatch(cleaned);
    if (match == null) return null;
    final isNegative = match.group(1) != null;
    final whole = int.parse(match.group(2) ?? '0');
    final fractionText = match.group(3) ?? '';
    if (fractionText.length > currency.minorUnitDigits) return null;
    final fraction = fractionText.isEmpty
        ? 0
        : int.parse(fractionText.padRight(currency.minorUnitDigits, '0'));
    final magnitude = whole * currency.minorUnitsPerMajor + fraction;
    return Money(
      minorUnits: isNegative ? -magnitude : magnitude,
      currency: currency,
    );
  }

  final int minorUnits;
  final Currency currency;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;
  bool get isPositive => minorUnits > 0;

  /// The major-unit value as a double, for display and charting only.
  double get toDouble => minorUnits / currency.minorUnitsPerMajor;

  Money get abs => isNegative ? -this : this;

  Money operator -() => Money(minorUnits: -minorUnits, currency: currency);

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(
      minorUnits: minorUnits + other.minorUnits,
      currency: currency,
    );
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(
      minorUnits: minorUnits - other.minorUnits,
      currency: currency,
    );
  }

  /// Multiplies by a scalar, rounding half away from zero.
  Money operator *(num factor) => Money(
    minorUnits: _roundHalfAwayFromZero(minorUnits * factor),
    currency: currency,
  );

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// This amount as a fraction of [total] (0.0 to 1.0 when both positive).
  /// Returns 0 when [total] is zero to keep progress bars well-defined.
  double ratioOf(Money total) {
    _assertSameCurrency(total);
    if (total.isZero) return 0;
    return minorUnits / total.minorUnits;
  }

  /// Splits the amount into [parts] shares that sum exactly to the original,
  /// giving any leftover minor units to the earliest shares.
  List<Money> allocate(int parts) {
    if (parts <= 0) {
      throw ArgumentError.value(parts, 'parts', 'must be positive');
    }
    final base = minorUnits ~/ parts;
    final remainder = minorUnits.abs() % parts;
    final sign = isNegative ? -1 : 1;
    return List<Money>.generate(parts, (index) {
      final extra = index < remainder ? sign : 0;
      return Money(minorUnits: base + extra, currency: currency);
    });
  }

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  void _assertSameCurrency(Money other) {
    if (other.currency != currency) {
      throw CurrencyMismatchException(currency, other.currency);
    }
  }

  static int _roundHalfAwayFromZero(num value) {
    return value.isNegative ? -(-value + 0.5).floor() : (value + 0.5).floor();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          minorUnits == other.minorUnits &&
          currency == other.currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => 'Money($minorUnits ${currency.code})';
}

/// Sums an iterable of amounts in one currency. An empty iterable needs the
/// currency to produce a zero.
extension MoneyIterable on Iterable<Money> {
  Money sum(Currency currency) =>
      fold(Money.zero(currency), (total, amount) => total + amount);
}
