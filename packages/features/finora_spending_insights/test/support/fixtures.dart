import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';

/// Mid-June so "this month" has 15 elapsed days of 30.
final clock = FixedClock(DateTime(2026, 6, 15, 12));

Money gbp(int minor) => Money(minorUnits: minor, currency: Currency.gbp);

Transaction transaction({
  required String id,
  required int amountMinor,
  required int daysAgo,
  String merchant = 'Tesco',
  TransactionCategory category = TransactionCategory.groceries,
  Currency currency = Currency.gbp,
  TransactionStatus status = TransactionStatus.cleared,
}) => Transaction(
  id: id,
  accountId: 'acc-current',
  merchant: merchant,
  category: category,
  amount: Money(minorUnits: amountMinor, currency: currency),
  date: clock.now().subtract(Duration(days: daysAgo)),
  status: status,
);

/// A June with groceries, dining, a salary and a transfer that must be
/// ignored.
final List<Transaction> juneTransactions = [
  transaction(id: 't1', amountMinor: -4000, daysAgo: 1),
  transaction(id: 't2', amountMinor: -6000, daysAgo: 1),
  transaction(
    id: 't3',
    amountMinor: -2500,
    daysAgo: 3,
    merchant: 'Dishoom',
    category: TransactionCategory.dining,
  ),
  transaction(
    id: 't4',
    amountMinor: 300000,
    daysAgo: 10,
    merchant: 'Acme Ltd',
    category: TransactionCategory.income,
  ),
  transaction(
    id: 't5',
    amountMinor: -50000,
    daysAgo: 2,
    merchant: 'Savings pot',
    category: TransactionCategory.transfer,
  ),
  transaction(
    id: 't6',
    amountMinor: -999,
    daysAgo: 2,
    merchant: 'Euro shop',
    currency: Currency.eur,
  ),
];
