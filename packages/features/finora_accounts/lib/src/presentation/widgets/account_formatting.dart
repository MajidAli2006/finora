import 'package:finora_accounts/l10n/generated/accounts_localizations.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware formatting shared by the accounts widgets.
final class AccountFormatting {
  AccountFormatting.of(BuildContext context)
    : locale = Localizations.localeOf(context).toString(),
      l10n = AccountsLocalizations.of(context);

  /// What a masked amount looks like; the same width whatever the value so
  /// toggling privacy mode does not reflow the layout.
  static const mask = '••••••';

  final String locale;
  final AccountsLocalizations l10n;

  late final MoneyFormatter money = MoneyFormatter(locale: locale);

  String balance(Money amount, {required bool hidden}) =>
      hidden ? mask : money.format(amount);

  String signed(Money amount) => money.format(amount, showSign: true);

  String shortDate(DateTime date) => DateFormat.MMMd(locale).format(date);

  String relativeTime(DateTime date, {required DateTime now}) {
    final sameDay =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return sameDay
        ? DateFormat.jm(locale).format(date)
        : DateFormat.MMMd(locale).add_jm().format(date);
  }
}
