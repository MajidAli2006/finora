import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockAccounts extends Mock implements AccountRepository {}

class _MockPreferences extends Mock implements AccountPreferencesRepository {}

class _MockTransactions extends Mock implements TransactionRepository {}

class _MockGoals extends Mock implements SavingsGoalRepository {}

class _FakeNavigation implements DashboardNavigation {
  final calls = <String>[];

  @override
  void openAccounts() => calls.add('accounts');
  @override
  void openAccount(Account account) => calls.add('account:${account.id}');
  @override
  void openTransactions() => calls.add('transactions');
  @override
  void openTransaction(Transaction transaction) =>
      calls.add('transaction:${transaction.id}');
  @override
  void openGoals() => calls.add('goals');
  @override
  void openGoal(SavingsGoal goal) => calls.add('goal:${goal.id}');
  @override
  void openInsights() => calls.add('insights');
  @override
  void openNotifications() => calls.add('notifications');
  @override
  void openSettings() => calls.add('settings');
}

void main() {
  late _MockAccounts accountsRepo;
  late _MockPreferences preferences;
  late _MockTransactions transactionsRepo;
  late _MockGoals goalsRepo;
  late _FakeNavigation navigation;

  setUpAll(() {
    registerFallbackValue(TransactionFilter.none);
    registerFallbackValue(const PageRequest(offset: 0, limit: 5));
  });

  setUp(() {
    accountsRepo = _MockAccounts();
    preferences = _MockPreferences();
    transactionsRepo = _MockTransactions();
    goalsRepo = _MockGoals();
    navigation = _FakeNavigation();
    when(() => preferences.balancesHidden()).thenAnswer((_) async => false);
    when(
      () => accountsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Result.success(accounts));
    when(
      () => transactionsRepo.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => Result.success(
        Page(items: transactions, offset: 0, totalCount: 5),
      ),
    );
    when(
      () => goalsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Result.success(goals));
  });

  Future<void> pump(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpApp(
        DashboardPage(
          createCubit: (_) => DashboardCubit(
            accounts: accountsRepo,
            preferences: preferences,
            transactions: transactionsRepo,
            goals: goalsRepo,
            analytics: const NoOpAnalyticsTracker(),
          ),
          navigation: navigation,
          clock: clock,
          displayName: 'Alex Morgan',
          unreadNotifications: 3,
        ),
        localizationsDelegates: [
          ...DashboardLocalizations.localizationsDelegates,
          ...AccountsLocalizations.localizationsDelegates,
          ...TransactionsLocalizations.localizationsDelegates,
          ...SavingsGoalsLocalizations.localizationsDelegates,
        ],
        height: 2000,
        textScale: textScale,
      );

  testWidgets('greets by first name and renders every section', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(find.byType(NetWorthCard), findsOneWidget);
    expect(find.byType(AccountCard), findsWidgets);
    expect(find.byType(TransactionTile), findsNWidgets(5));
    expect(find.byType(GoalCard), findsNWidgets(3));
    expect(find.byTooltip('3 unread notifications'), findsOneWidget);
  });

  testWidgets('shortcuts and section links navigate', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Insights'));
    await tester.tap(find.text('See all').first);
    await tester.tap(find.byType(TransactionTile).first);
    await tester.tap(find.byType(GoalCard).first);
    await tester.tap(find.byTooltip('3 unread notifications'));
    expect(navigation.calls, [
      'insights',
      'accounts',
      'transaction:t0',
      'goal:g-soon',
      'notifications',
    ]);
  });

  testWidgets('a failed section shows an inline retry that reloads it', (
    tester,
  ) async {
    when(
      () => goalsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load this section."), findsOneWidget);
    expect(find.byType(GoalCard), findsNothing);

    when(
      () => goalsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Result.success(goals));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalCard), findsNWidgets(3));
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    await pump(tester, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AccountCard), findsWidgets);
    expect(find.byType(GoalCard), findsNWidgets(3));
  });
}
