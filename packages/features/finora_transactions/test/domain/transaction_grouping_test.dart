import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  test('groups by calendar day in input order and nets each day', () {
    final items = [
      transaction(id: '1', date: DateTime(2026, 6, 15, 18), amountMinor: -500),
      transaction(id: '2', date: DateTime(2026, 6, 15, 9), amountMinor: 2000),
      transaction(id: '3', date: DateTime(2026, 6, 14, 23), amountMinor: -300),
    ];
    final groups = TransactionGrouping.byDay(items, currency: Currency.gbp);
    expect(groups, hasLength(2));
    expect(groups[0].day, DateTime(2026, 6, 15));
    expect(groups[0].transactions.map((t) => t.id), ['1', '2']);
    expect(
      groups[0].net,
      const Money(minorUnits: 1500, currency: Currency.gbp),
    );
    expect(groups[1].day, DateTime(2026, 6, 14));
    expect(groups[1].net.minorUnits, -300);
  });

  test('an empty list yields no groups', () {
    expect(
      TransactionGrouping.byDay(const [], currency: Currency.gbp),
      isEmpty,
    );
  });

  test('nets only the home currency and flags the rest', () {
    Transaction usd(String id, int minor) => Transaction(
      id: id,
      accountId: 'acc',
      merchant: 'Travel',
      category: TransactionCategory.other,
      amount: Money(minorUnits: minor, currency: Currency.usd),
      date: DateTime(2026, 6, 15, 10),
      status: TransactionStatus.cleared,
    );
    final items = [
      transaction(id: '1', date: DateTime(2026, 6, 15, 18), amountMinor: 2000),
      usd('2', -3000),
      transaction(id: '3', date: DateTime(2026, 6, 14, 9), amountMinor: -500),
    ];
    final groups = TransactionGrouping.byDay(items, currency: Currency.gbp);

    final mixedDay = groups.firstWhere((g) => g.day == DateTime(2026, 6, 15));
    expect(mixedDay.transactions, hasLength(2), reason: 'both are listed');
    expect(
      mixedDay.net,
      const Money(minorUnits: 2000, currency: Currency.gbp),
      reason: 'the USD amount is not added',
    );
    expect(mixedDay.hasOtherCurrencies, isTrue);

    final plainDay = groups.firstWhere((g) => g.day == DateTime(2026, 6, 14));
    expect(plainDay.hasOtherCurrencies, isFalse);
  });
}
