import 'package:equatable/equatable.dart';

/// ISO 4217 currency with the number of minor-unit digits it uses.
///
/// Only the currencies the demo dataset needs are predefined; new ones are
/// plain constants, no registry lookup required.
final class Currency extends Equatable {
  const Currency({
    required this.code,
    required this.minorUnitDigits,
    required this.symbol,
  });

  /// Three-letter ISO code, e.g. `GBP`.
  final String code;

  /// Decimal places of the minor unit (2 for most currencies, 0 for JPY).
  final int minorUnitDigits;

  /// Symbol used when a locale-specific one is unavailable.
  final String symbol;

  static const gbp = Currency(code: 'GBP', minorUnitDigits: 2, symbol: '£');
  static const usd = Currency(code: 'USD', minorUnitDigits: 2, symbol: r'$');
  static const eur = Currency(code: 'EUR', minorUnitDigits: 2, symbol: '€');
  static const aed = Currency(code: 'AED', minorUnitDigits: 2, symbol: 'د.إ');
  static const jpy = Currency(code: 'JPY', minorUnitDigits: 0, symbol: '¥');

  static const List<Currency> values = [gbp, usd, eur, aed, jpy];

  /// Looks a currency up by ISO code. Returns `null` for unknown codes so
  /// callers decide whether that is a validation error or a fallback.
  static Currency? fromCode(String code) {
    final normalised = code.toUpperCase();
    for (final currency in values) {
      if (currency.code == normalised) return currency;
    }
    return null;
  }

  /// Like [fromCode], but an unknown code is a [FormatException]. Data that
  /// arrives in a currency the app cannot represent must fail to parse,
  /// never be read as if it were another currency.
  static Currency parse(String code) =>
      fromCode(code) ??
      (throw FormatException('Unsupported currency code', code));

  /// 10^[minorUnitDigits]; the number of minor units in one major unit.
  int get minorUnitsPerMajor {
    var factor = 1;
    for (var i = 0; i < minorUnitDigits; i++) {
      factor *= 10;
    }
    return factor;
  }

  @override
  List<Object?> get props => [code];

  @override
  String toString() => code;
}
