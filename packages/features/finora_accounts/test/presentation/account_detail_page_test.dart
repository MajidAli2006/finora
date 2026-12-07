import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockAccounts extends Mock implements AccountRepository {}

class _MockTransactions extends Mock implements TransactionRepository {}

class _FakeNavigation implements AccountsNavigation {
  final openedTransactions = <Transaction>[];
  final openedHistories = <Account>[];

  @override
  void openAccount(Account account) {}

  @override
  void openAccountTransactions(Account account) => openedHistories.add(account);

  @override
  void openTransaction(Transaction transaction) =>
      openedTransactions.add(transaction);
}

void main() {
  late _MockAccounts accounts;
  late _MockTransactions transactions;
  late _FakeNavigation navigation;

  final current = account();

  setUpAll(() {
    registerFallbackValue(DateRange.lastDays(1, now: clock.now()));
  });

  setUp(() {
    accounts = _MockAccounts();
    transactions = _MockTransactions();
    navigation = _FakeNavigation();
  });

  void stubActivity(Result<List<Transaction>> result) => when(
    () => transactions.fetchInRange(
      any(),
      accountId: any(named: 'accountId'),
      cancelToken: any(named: 'cancelToken'),
    ),
  ).thenAnswer((_) async => result);

  Future<void> pumpPage(
    WidgetTester tester, {
    Account? initial,
    double textScale = 1,
  }) => tester.pumpApp(
    AccountDetailPage(
      createCubit: (_) => AccountDetailCubit(
        accounts: accounts,
        transactions: transactions,
        clock: clock,
        accountId: current.id,
        initial: initial,
      ),
      navigation: navigation,
      clock: clock,
    ),
    localizationsDelegates: [
      ...AccountsLocalizations.localizationsDelegates,
      ...TransactionsLocalizations.localizationsDelegates,
    ],
    textScale: textScale,
  );

  testWidgets('renders the header at once, then the chart and activity', (
    tester,
  ) async {
    stubActivity(
      Result.success([
        transaction(id: 't1', amountMinor: -1250, daysAgo: 0),
        transaction(
          id: 't2',
          amountMinor: 250000,
          daysAgo: 2,
          merchant: 'Northwind Ltd',
          category: TransactionCategory.income,
        ),
      ]),
    );
    await pumpPage(tester, initial: current);
    expect(find.text('Everyday Current'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('Tesco'), findsOneWidget);
    expect(find.text('Northwind Ltd'), findsOneWidget);
    expect(find.text('Down £2,133.02'), findsOneWidget);

    await tester.tap(find.text('View all'));
    expect(navigation.openedHistories.single.id, current.id);
    await tester.tap(find.text('Tesco'));
    expect(navigation.openedTransactions.single.id, 't1');
  });

  testWidgets('shows an inline notice when only activity fails', (
    tester,
  ) async {
    when(
      () => accounts.fetchById(any(), cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Result.success(current));
    stubActivity(const Result.failure(NetworkFailure()));
    await pumpPage(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Everyday Current'), findsOneWidget);
    expect(find.text("Recent activity couldn't be loaded."), findsOneWidget);
    expect(find.text('View all'), findsNothing);
  });

  testWidgets('shows the failure state when the account cannot load', (
    tester,
  ) async {
    when(
      () => accounts.fetchById(any(), cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Result.failure(NotFoundFailure()));
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load this account."), findsOneWidget);
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    stubActivity(
      Result.success([
        transaction(id: 't1', amountMinor: -1250, daysAgo: 0),
        transaction(
          id: 't2',
          amountMinor: 250000,
          daysAgo: 2,
          merchant: 'Northwind Ltd',
          category: TransactionCategory.income,
        ),
      ]),
    );
    await pumpPage(tester, initial: current, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(current.name), findsWidgets);
  });
}
