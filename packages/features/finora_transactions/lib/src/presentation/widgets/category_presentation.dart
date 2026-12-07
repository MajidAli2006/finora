import 'package:finora_transactions/l10n/generated/transactions_localizations.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';
import 'package:flutter/material.dart';

/// Icon and label for each category, kept out of the domain layer.
extension TransactionCategoryPresentation on TransactionCategory {
  IconData get icon => switch (this) {
    TransactionCategory.groceries => Icons.local_grocery_store_outlined,
    TransactionCategory.dining => Icons.restaurant_outlined,
    TransactionCategory.transport => Icons.directions_bus_outlined,
    TransactionCategory.housing => Icons.home_outlined,
    TransactionCategory.utilities => Icons.bolt_outlined,
    TransactionCategory.entertainment => Icons.movie_outlined,
    TransactionCategory.health => Icons.favorite_outline,
    TransactionCategory.shopping => Icons.shopping_bag_outlined,
    TransactionCategory.income => Icons.work_outline,
    TransactionCategory.transfer => Icons.swap_horiz_rounded,
    TransactionCategory.subscriptions => Icons.autorenew_rounded,
    TransactionCategory.other => Icons.category_outlined,
  };

  String label(TransactionsLocalizations l10n) => switch (this) {
    TransactionCategory.groceries => l10n.categoryGroceries,
    TransactionCategory.dining => l10n.categoryDining,
    TransactionCategory.transport => l10n.categoryTransport,
    TransactionCategory.housing => l10n.categoryHousing,
    TransactionCategory.utilities => l10n.categoryUtilities,
    TransactionCategory.entertainment => l10n.categoryEntertainment,
    TransactionCategory.health => l10n.categoryHealth,
    TransactionCategory.shopping => l10n.categoryShopping,
    TransactionCategory.income => l10n.categoryIncome,
    TransactionCategory.transfer => l10n.categoryTransfer,
    TransactionCategory.subscriptions => l10n.categorySubscriptions,
    TransactionCategory.other => l10n.categoryOther,
  };
}
