import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';

/// Wire/cache representation. Dates are ISO strings in the API and the
/// cache; the fixture form uses relative offsets, see `fromFixture`.
final class TransactionDto {
  const TransactionDto({
    required this.id,
    required this.accountId,
    required this.merchant,
    required this.category,
    required this.amountMinor,
    required this.currency,
    required this.date,
    required this.status,
    this.note,
  });

  factory TransactionDto.fromJson(Map<String, Object?> json) => TransactionDto(
    id: json['id']! as String,
    accountId: json['accountId']! as String,
    merchant: json['merchant']! as String,
    category: json['category']! as String,
    amountMinor: (json['amountMinor']! as num).toInt(),
    currency: json['currency']! as String,
    date: DateTime.parse(json['date']! as String),
    status: json['status']! as String,
    note: json['note'] as String?,
  );

  /// Fixture rows carry `daysAgo` and `hour` instead of a date so demo data
  /// is always recent; [now] anchors them.
  factory TransactionDto.fromFixture(
    Map<String, Object?> json, {
    required DateTime now,
  }) {
    final daysAgo = (json['daysAgo']! as num).toInt();
    final hour = (json['hour']! as num).toInt();
    final day = DateTime(now.year, now.month, now.day - daysAgo, hour);
    return TransactionDto(
      id: json['id']! as String,
      accountId: json['accountId']! as String,
      merchant: json['merchant']! as String,
      category: json['category']! as String,
      amountMinor: (json['amountMinor']! as num).toInt(),
      currency: json['currency']! as String,
      date: day,
      status: json['status']! as String,
      note: json['note'] as String?,
    );
  }

  factory TransactionDto.fromEntity(Transaction t) => TransactionDto(
    id: t.id,
    accountId: t.accountId,
    merchant: t.merchant,
    category: t.category.name,
    amountMinor: t.amount.minorUnits,
    currency: t.amount.currency.code,
    date: t.date,
    status: t.status.name,
    note: t.note,
  );

  final String id;
  final String accountId;
  final String merchant;
  final String category;
  final int amountMinor;
  final String currency;
  final DateTime date;
  final String status;
  final String? note;

  Map<String, Object?> toJson() => {
    'id': id,
    'accountId': accountId,
    'merchant': merchant,
    'category': category,
    'amountMinor': amountMinor,
    'currency': currency,
    'date': date.toIso8601String(),
    'status': status,
    'note': note,
  };

  Transaction toEntity() => Transaction(
    id: id,
    accountId: accountId,
    merchant: merchant,
    category: TransactionCategory.fromKey(category),
    amount: Money(
      minorUnits: amountMinor,
      currency: Currency.parse(currency),
    ),
    date: date,
    status: status == 'pending'
        ? TransactionStatus.pending
        : TransactionStatus.cleared,
    note: note,
  );
}
