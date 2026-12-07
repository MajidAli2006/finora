import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final groceries = transaction(id: 'a', note: 'Weekly shop');
  final salary = transaction(
    id: 'b',
    merchant: 'Northwind Ltd',
    category: TransactionCategory.income,
    amountMinor: 342000,
    accountId: 'acc-savings',
    date: DateTime(2026, 5, 2),
  );

  test('the empty filter matches everything', () {
    expect(TransactionFilter.none.isEmpty, isTrue);
    expect(TransactionFilter.none.matches(groceries), isTrue);
    expect(TransactionFilter.none.matches(salary), isTrue);
  });

  test('direction splits income from expenses', () {
    const income = TransactionFilter(direction: TransactionDirection.income);
    const expenses = TransactionFilter(
      direction: TransactionDirection.expenses,
    );
    expect(income.matches(salary), isTrue);
    expect(income.matches(groceries), isFalse);
    expect(expenses.matches(groceries), isTrue);
    expect(expenses.matches(salary), isFalse);
  });

  test('query matches merchant or note case-insensitively', () {
    expect(const TransactionFilter(query: 'tesco').matches(groceries), isTrue);
    expect(const TransactionFilter(query: 'WEEKLY').matches(groceries), isTrue);
    expect(const TransactionFilter(query: 'north').matches(groceries), isFalse);
  });

  test('account, categories and range narrow the result', () {
    expect(
      const TransactionFilter(accountId: 'acc-savings').matches(groceries),
      isFalse,
    );
    expect(
      const TransactionFilter(
        categories: {TransactionCategory.income},
      ).matches(salary),
      isTrue,
    );
    final may = TransactionFilter(range: DateRange.month(DateTime(2026, 5)));
    expect(may.matches(salary), isTrue);
    expect(may.matches(groceries), isFalse);
  });

  test('hasUserFilters ignores the account scope', () {
    expect(const TransactionFilter(accountId: 'x').hasUserFilters, isFalse);
    expect(const TransactionFilter(query: 'x').hasUserFilters, isTrue);
  });

  test('copyWith can clear nullable fields through a thunk', () {
    const scoped = TransactionFilter(accountId: 'acc-1', query: 'a');
    final cleared = scoped.copyWith(accountId: () => null, query: '');
    expect(cleared.accountId, isNull);
    expect(cleared.isEmpty, isTrue);
  });
}
