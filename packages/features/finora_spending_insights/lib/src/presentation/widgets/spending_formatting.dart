import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/l10n/generated/spending_insights_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

final class SpendingFormatting {
  SpendingFormatting.of(BuildContext context)
    : locale = Localizations.localeOf(context).toString(),
      l10n = SpendingInsightsLocalizations.of(context);

  final String locale;
  final SpendingInsightsLocalizations l10n;

  late final MoneyFormatter money = MoneyFormatter(locale: locale);

  String percent(double ratio) =>
      NumberFormat.percentPattern(locale).format(ratio);

  String dayOfMonth(DateTime day) => DateFormat.d(locale).format(day);

  String shortDate(DateTime day) => DateFormat.MMMd(locale).format(day);
}
