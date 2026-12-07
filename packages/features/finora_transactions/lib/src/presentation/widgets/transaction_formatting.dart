import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/l10n/generated/transactions_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware formatting used by every transaction widget.
final class TransactionFormatting {
  TransactionFormatting.of(BuildContext context)
    : locale = Localizations.localeOf(context).toString(),
      l10n = TransactionsLocalizations.of(context);

  final String locale;
  final TransactionsLocalizations l10n;

  late final MoneyFormatter money = MoneyFormatter(locale: locale);

  String signedAmount(Money amount) => money.format(amount, showSign: true);

  /// "Today", "Yesterday" or a short date.
  String dayLabel(DateTime day, {required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(DateTime(day.year, day.month, day.day));
    if (difference.inDays == 0) return l10n.today;
    if (difference.inDays == 1) return l10n.yesterday;
    return DateFormat.MMMEd(locale).format(day);
  }

  String time(DateTime date) => DateFormat.jm(locale).format(date);

  String fullDate(DateTime date) =>
      DateFormat.yMMMMEEEEd(locale).add_jm().format(date);
}
