import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 12));

Money gbp(int minor) => Money(minorUnits: minor, currency: Currency.gbp);

Account account({
  String id = 'acc-current',
  String name = 'Everyday Current',
  AccountType type = AccountType.current,
  String institution = 'Monzo',
  String maskedNumber = '4821',
  int balanceMinor = 241698,
  int openingBalanceMinor = 455000,
  int colorIndex = 0,
  DateTime? lastUpdated,
}) => Account(
  id: id,
  name: name,
  type: type,
  institution: institution,
  maskedNumber: maskedNumber,
  balance: gbp(balanceMinor),
  openingBalance: gbp(openingBalanceMinor),
  colorIndex: colorIndex,
  lastUpdated: lastUpdated ?? clock.now().subtract(const Duration(hours: 2)),
);

Map<String, Object?> fixtureRow({
  required String id,
  String name = 'Everyday Current',
  String type = 'current',
  String institution = 'Monzo',
  String maskedNumber = '4821',
  int openingBalanceMinor = 455000,
  int balanceMinor = 241698,
  int colorIndex = 0,
  int lastUpdatedHoursAgo = 2,
}) => {
  'id': id,
  'name': name,
  'type': type,
  'institution': institution,
  'maskedNumber': maskedNumber,
  'currency': 'GBP',
  'openingBalanceMinor': openingBalanceMinor,
  'balanceMinor': balanceMinor,
  'colorIndex': colorIndex,
  'lastUpdatedHoursAgo': lastUpdatedHoursAgo,
};

Transaction transaction({
  required String id,
  required int amountMinor,
  required int daysAgo,
  String accountId = 'acc-current',
  String merchant = 'Tesco',
  TransactionCategory category = TransactionCategory.groceries,
}) => Transaction(
  id: id,
  accountId: accountId,
  merchant: merchant,
  category: category,
  amount: gbp(amountMinor),
  date: clock.now().subtract(Duration(days: daysAgo)),
  status: TransactionStatus.cleared,
);
