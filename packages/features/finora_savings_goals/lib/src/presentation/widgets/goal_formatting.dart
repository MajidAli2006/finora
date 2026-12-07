import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware formatting shared by the goals widgets.
final class GoalFormatting {
  GoalFormatting.of(BuildContext context)
    : locale = Localizations.localeOf(context).toString(),
      l10n = SavingsGoalsLocalizations.of(context);

  final String locale;
  final SavingsGoalsLocalizations l10n;

  late final MoneyFormatter money = MoneyFormatter(locale: locale);

  String date(DateTime date) => DateFormat.yMMMd(locale).format(date);

  String percent(double progress) =>
      NumberFormat.percentPattern(locale).format(progress);
}
