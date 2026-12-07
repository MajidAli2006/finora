import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 9));

Money gbp(int minor) => Money(minorUnits: minor, currency: Currency.gbp);

final accounts = [
  Account(
    id: 'acc-current',
    name: 'Everyday Current',
    type: AccountType.current,
    institution: 'Monzo',
    maskedNumber: '4821',
    balance: gbp(241698),
    openingBalance: gbp(455000),
    colorIndex: 0,
    lastUpdated: clock.now(),
  ),
  Account(
    id: 'acc-credit',
    name: 'Platinum Card',
    type: AccountType.credit,
    institution: 'Amex',
    maskedNumber: '1009',
    balance: gbp(-62045),
    openingBalance: gbp(0),
    colorIndex: 1,
    lastUpdated: clock.now(),
  ),
];

final List<Transaction> transactions = [
  for (var i = 0; i < 5; i++)
    Transaction(
      id: 't$i',
      accountId: 'acc-current',
      merchant: 'Merchant $i',
      category: TransactionCategory.groceries,
      amount: gbp(-1000 * (i + 1)),
      date: clock.now().subtract(Duration(days: i)),
      status: TransactionStatus.cleared,
    ),
];

SavingsGoal goal({
  required String id,
  required String name,
  int savedMinor = 10000,
  int targetMinor = 50000,
  int? deadlineDaysAhead,
}) => SavingsGoal(
  id: id,
  name: name,
  icon: GoalIcon.other,
  target: gbp(targetMinor),
  saved: gbp(savedMinor),
  createdAt: clock.now().subtract(const Duration(days: 30)),
  colorIndex: 0,
  deadline: deadlineDaysAhead == null
      ? null
      : clock.now().add(Duration(days: deadlineDaysAhead)),
);

final List<SavingsGoal> goals = [
  goal(id: 'g-undated', name: 'Rainy day'),
  goal(id: 'g-funded', name: 'Done', savedMinor: 50000),
  goal(id: 'g-soon', name: 'Soon', deadlineDaysAhead: 10),
  goal(id: 'g-later', name: 'Later', deadlineDaysAhead: 90),
  goal(id: 'g-latest', name: 'Latest', deadlineDaysAhead: 300),
];
