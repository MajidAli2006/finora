import 'package:finora_core/src/money/money.dart';
import 'package:intl/intl.dart';

/// Locale-aware formatting of [Money]. Formatting is the one place a monetary
/// value becomes a double, and only after all arithmetic is finished.
final class MoneyFormatter {
  const MoneyFormatter({required this.locale});

  final String locale;

  /// Full amount with symbol, e.g. `£1,234.56` or `-£12.00`.
  String format(Money money, {bool showSign = false}) {
    final formatter = NumberFormat.currency(
      locale: locale,
      name: money.currency.code,
      symbol: money.currency.symbol,
      decimalDigits: money.currency.minorUnitDigits,
    );
    final formatted = formatter.format(money.toDouble);
    if (showSign && money.isPositive) return '+$formatted';
    return formatted;
  }

  /// Short form for tight spaces: `£1.2k`, `£3.4M`. Falls back to [format]
  /// below one thousand.
  String compact(Money money) {
    final absolute = money.abs.toDouble;
    if (absolute < 1000) return format(money);
    final formatter = NumberFormat.compactCurrency(
      locale: locale,
      name: money.currency.code,
      symbol: money.currency.symbol,
    );
    return formatter.format(money.toDouble);
  }

  /// Amount without any currency symbol, for amount input fields.
  String plain(Money money) {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: money.currency.minorUnitDigits,
    );
    return formatter.format(money.toDouble);
  }
}
