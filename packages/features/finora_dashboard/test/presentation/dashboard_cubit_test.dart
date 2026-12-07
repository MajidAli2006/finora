import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockAccounts extends Mock implements AccountRepository {}

class _MockPreferences extends Mock implements AccountPreferencesRepository {}

class _MockTransactions extends Mock implements TransactionRepository {}

class _MockGoals extends Mock implements SavingsGoalRepository {}

void main() {
  late _MockAccounts accountsRepo;
  late _MockPreferences preferences;
  late _MockTransactions transactionsRepo;
  late _MockGoals goalsRepo;

  setUpAll(() {
    registerFallbackValue(TransactionFilter.none);
    registerFallbackValue(const PageRequest(offset: 0, limit: 5));
  });

  setUp(() {
    accountsRepo = _MockAccounts();
    preferences = _MockPreferences();
    transactionsRepo = _MockTransactions();
    goalsRepo = _MockGoals();
    when(() => preferences.balancesHidden()).thenAnswer((_) async => false);
    when(
      () => preferences.setBalancesHidden(hidden: any(named: 'hidden')),
    ).thenAnswer((_) async {});
  });

  void stubAccounts(Result<List<Account>> r) => when(
    () => accountsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => r);
  void stubTransactions(Result<Page<Transaction>> r) => when(
    () => transactionsRepo.fetchPage(
      any(),
      any(),
      cancelToken: any(named: 'cancelToken'),
    ),
  ).thenAnswer((_) async => r);
  void stubGoals(Result<List<SavingsGoal>> r) => when(
    () => goalsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => r);

  DashboardCubit build() => DashboardCubit(
    accounts: accountsRepo,
    preferences: preferences,
    transactions: transactionsRepo,
    goals: goalsRepo,
    analytics: const NoOpAnalyticsTracker(),
  );

  final page = Page(items: transactions, offset: 0, totalCount: 40);

  blocTest<DashboardCubit, DashboardState>(
    'load fills every section, summarises net worth and trims goals',
    build: build,
    setUp: () {
      stubAccounts(Result.success(accounts));
      stubTransactions(Result.success(page));
      stubGoals(Result.success(goals));
      when(() => preferences.balancesHidden()).thenAnswer((_) async => true);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const DashboardState(status: DashboardStatus.loading),
      isA<DashboardState>()
          .having((s) => s.status, 'status', DashboardStatus.success)
          .having((s) => s.summary?.total, 'net worth', gbp(179653))
          .having((s) => s.recent, 'recent', transactions)
          .having((s) => s.balancesHidden, 'hidden', true)
          .having((s) => s.failedSections, 'failed', isEmpty)
          // Funded goals drop out; dated goals come first, nearest deadline
          // first; the undated one only if room remains.
          .having((s) => s.goals.map((g) => g.id), 'goals', [
            'g-soon',
            'g-later',
            'g-latest',
          ]),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'one failing section is reported inline while the rest render',
    build: build,
    setUp: () {
      stubAccounts(Result.success(accounts));
      stubTransactions(const Result.failure(NetworkFailure()));
      stubGoals(Result.success(goals));
    },
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<DashboardState>()
          .having((s) => s.status, 'status', DashboardStatus.success)
          .having((s) => s.accounts, 'accounts', accounts)
          .having((s) => s.failedSections, 'failed', {
            DashboardSection.activity,
          }),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'every section failing with nothing shown is a failure',
    build: build,
    setUp: () {
      stubAccounts(const Result.failure(OfflineFailure()));
      stubTransactions(const Result.failure(OfflineFailure()));
      stubGoals(const Result.failure(OfflineFailure()));
    },
    act: (cubit) => cubit.load(),
    skip: 1,
    expect: () => [
      isA<DashboardState>().having(
        (s) => s.status,
        'status',
        DashboardStatus.failure,
      ),
    ],
  );

  blocTest<DashboardCubit, DashboardState>(
    'retrying a section reloads only it and clears its failure',
    build: build,
    setUp: () {
      stubAccounts(Result.success(accounts));
      stubTransactions(const Result.failure(NetworkFailure()));
      stubGoals(Result.success(goals));
    },
    act: (cubit) async {
      await cubit.load();
      stubTransactions(Result.success(page));
      await cubit.retry(DashboardSection.activity);
    },
    skip: 2,
    expect: () => [
      isA<DashboardState>().having(
        (s) => s.retrying,
        'retrying',
        {DashboardSection.activity},
      ),
      isA<DashboardState>()
          .having((s) => s.retrying, 'retrying', isEmpty)
          .having((s) => s.failedSections, 'failed', isEmpty)
          .having((s) => s.recent, 'recent', transactions),
    ],
    verify: (_) {
      verify(
        () => accountsRepo.fetchAll(cancelToken: any(named: 'cancelToken')),
      ).called(1);
      verify(
        () => transactionsRepo.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(2);
    },
  );

  blocTest<DashboardCubit, DashboardState>(
    'toggling privacy persists the preference',
    build: build,
    act: (cubit) => cubit.toggleBalancesHidden(),
    expect: () => [const DashboardState(balancesHidden: true)],
    verify: (_) =>
        verify(() => preferences.setBalancesHidden(hidden: true)).called(1),
  );

  test('a reload supersedes a section retry and clears its flag', () async {
    stubAccounts(Result.success(accounts));
    stubTransactions(const Result.failure(NetworkFailure()));
    stubGoals(Result.success(goals));
    final cubit = build();
    await cubit.load();

    final slow = Completer<Result<Page<Transaction>>>();
    when(
      () => transactionsRepo.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) => slow.future);
    final retry = cubit.retry(DashboardSection.activity);
    expect(cubit.state.isRetrying(DashboardSection.activity), isTrue);

    stubTransactions(Result.success(page));
    await cubit.load();
    expect(cubit.state.retrying, isEmpty, reason: 'the reload replaced it');
    expect(cubit.state.recent, transactions);

    slow.complete(const Result.failure(NetworkFailure()));
    await retry;
    expect(cubit.state.retrying, isEmpty, reason: 'stale result dropped');
    expect(cubit.state.failedSections, isEmpty);
    await cubit.close();
  });
}
