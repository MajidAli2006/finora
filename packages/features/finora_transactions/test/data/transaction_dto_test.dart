import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:finora_transactions/src/data/models/transaction_dto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  test('fromFixture anchors daysAgo and hour to the given clock', () {
    final dto = TransactionDto.fromFixture(
      fixtureRow(id: 'x', daysAgo: 3, hour: 14),
      now: DateTime(2026, 6, 15, 23, 59),
    );
    expect(dto.date, DateTime(2026, 6, 12, 14));
  });

  test('round-trips through JSON and maps to the entity', () {
    final entity = transaction(
      note: 'n',
      status: TransactionStatus.pending,
      category: TransactionCategory.dining,
    );
    final dto = TransactionDto.fromEntity(entity);
    final restored = TransactionDto.fromJson(dto.toJson()).toEntity();
    expect(restored, entity);
    expect(restored.amount.currency, Currency.gbp);
  });

  test('an unknown category falls back but a known currency is kept', () {
    final dto = TransactionDto.fromJson({
      ...TransactionDto.fromEntity(transaction()).toJson(),
      'category': 'crypto',
    });
    expect(dto.toEntity().category, TransactionCategory.other);
    expect(dto.toEntity().amount.currency, Currency.gbp);
  });

  test('an unknown currency is rejected rather than coerced', () {
    final dto = TransactionDto.fromJson({
      ...TransactionDto.fromEntity(transaction()).toJson(),
      'currency': 'XYZ',
    });
    expect(dto.toEntity, throwsFormatException);
  });
}
