import 'package:finora_accounts/l10n/generated/accounts_localizations.dart';
import 'package:finora_accounts/src/domain/entities/account_type.dart';
import 'package:flutter/material.dart';

/// Icon and localised label for each account type.
extension AccountTypePresentation on AccountType {
  IconData get icon => switch (this) {
    AccountType.current => Icons.account_balance_wallet_outlined,
    AccountType.savings => Icons.savings_outlined,
    AccountType.credit => Icons.credit_card_outlined,
    AccountType.investment => Icons.show_chart_rounded,
  };

  String label(AccountsLocalizations l10n) => switch (this) {
    AccountType.current => l10n.typeCurrent,
    AccountType.savings => l10n.typeSavings,
    AccountType.credit => l10n.typeCredit,
    AccountType.investment => l10n.typeInvestment,
  };
}
