enum TransactionCategory {
  groceries,
  dining,
  transport,
  housing,
  utilities,
  entertainment,
  health,
  shopping,
  income,
  transfer,
  subscriptions,
  other;

  static TransactionCategory fromKey(String key) => values.firstWhere(
    (c) => c.name == key,
    orElse: () => TransactionCategory.other,
  );

  /// Categories that describe spending (used by budgets and insights).
  bool get isSpending =>
      this != TransactionCategory.income &&
      this != TransactionCategory.transfer;
}
