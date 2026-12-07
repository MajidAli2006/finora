import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 12));

Transaction transaction({
  String id = 'txn-1',
  String accountId = 'acc-current',
  String merchant = 'Tesco',
  TransactionCategory category = TransactionCategory.groceries,
  int amountMinor = -1250,
  DateTime? date,
  TransactionStatus status = TransactionStatus.cleared,
  String? note,
}) => Transaction(
  id: id,
  accountId: accountId,
  merchant: merchant,
  category: category,
  amount: Money(minorUnits: amountMinor, currency: Currency.gbp),
  date: date ?? clock.now(),
  status: status,
  note: note,
);

Map<String, Object?> fixtureRow({
  required String id,
  required int daysAgo,
  String accountId = 'acc-current',
  String merchant = 'Tesco',
  String category = 'groceries',
  int amountMinor = -1250,
  int hour = 10,
  String status = 'cleared',
  String? note,
}) => {
  'id': id,
  'accountId': accountId,
  'merchant': merchant,
  'category': category,
  'amountMinor': amountMinor,
  'currency': 'GBP',
  'daysAgo': daysAgo,
  'hour': hour,
  'status': status,
  'note': note,
};
