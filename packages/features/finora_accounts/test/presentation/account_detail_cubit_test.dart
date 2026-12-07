import 'package:bloc_test/bloc_test.dart';
import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockAccounts extends Mock implements AccountRepository {}

class _MockTransactions extends Mock implements TransactionRepository {}

void main() {
  late _MockAccounts accounts;
  late _MockTransactions transactions;

  final current = account(balanceMinor: 10000);
  final activity = [
    transaction(id: 't1', amountMinor: -2000, daysAgo: 0),
    transaction(id: 't2', amountMinor: 5000, daysAgo: 3),
  ];

  setUpAll(() {
    registerFallbackValue(DateRange.lastDays(1, now: clock.now()));
  });

  setUp(() {
    accounts = _MockAccounts();
    transactions = _MockTransactions();
  });

  AccountDetailCubit build({Account? initial}) => AccountDetailCubit(
    accounts: accounts,
    transactions: transactions,
    clock: clock,
    accountId: current.id,
    initial: initial,
    historyDays: 7,
    recentLimit: 1,
  );

  void stubAccount(Result<Account> result) => when(
    () => accounts.fetchById(any(), cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  void stubActivity(Result<List<Transaction>> result) => when(
    () => transactions.fetchInRange(
      any(),
      accountId: any(named: 'accountId'),
      cancelToken: any(named: 'cancelToken'),
    ),
  ).thenAnswer((_) async => result);

  blocTest<AccountDetailCubit, AccountDetailState>(
    'loads the account, then derives history and the newest transactions',
    build: build,
    setUp: () {
      stubAccount(Result.success(current));
      stubActivity(Result.success(activity));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      AccountDetailLoaded(account: current, isLoadingActivity: true),
      isA<AccountDetailLoaded>()
          .having((s) => s.history.length, 'days', 7)
          .having((s) => s.history.last.balance, 'today', gbp(10000))
          .having((s) => s.history.first.balance, 'first day', gbp(7000))
          .having((s) => s.recent.map((t) => t.id), 'recent', ['t1'])
          .having((s) => s.isLoadingActivity, 'loading', false),
    ],
    verify: (_) => verify(
      () => transactions.fetchInRange(
        any(),
        accountId: current.id,
        cancelToken: any(named: 'cancelToken'),
      ),
    ).called(1),
  );

  blocTest<AccountDetailCubit, AccountDetailState>(
    'skips the account round trip when given the account up front',
    build: () => build(initial: current),
    setUp: () => stubActivity(const Result.success([])),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<AccountDetailLoaded>()
          .having((s) => s.history, 'flat history', hasLength(7))
          .having((s) => s.recent, 'recent', isEmpty),
    ],
    verify: (_) => verifyNever(
      () => accounts.fetchById(any(), cancelToken: any(named: 'cancelToken')),
    ),
  );

  blocTest<AccountDetailCubit, AccountDetailState>(
    'reports the account failure',
    build: build,
    setUp: () => stubAccount(const Result.failure(NotFoundFailure())),
    act: (cubit) => cubit.load(),
    expect: () => [const AccountDetailFailed(NotFoundFailure())],
  );

  blocTest<AccountDetailCubit, AccountDetailState>(
    'keeps the account when only activity fails, and can retry it',
    build: build,
    setUp: () {
      stubAccount(Result.success(current));
      stubActivity(const Result.failure(NetworkFailure()));
    },
    act: (cubit) async {
      await cubit.load();
      stubActivity(Result.success(activity));
      await cubit.retryActivity();
    },
    expect: () => [
      AccountDetailLoaded(account: current, isLoadingActivity: true),
      AccountDetailLoaded(account: current, activityUnavailable: true),
      AccountDetailLoaded(account: current, isLoadingActivity: true),
      isA<AccountDetailLoaded>()
          .having((s) => s.activityUnavailable, 'unavailable', false)
          .having((s) => s.recent, 'recent', hasLength(1)),
    ],
  );
}
