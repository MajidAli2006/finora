import 'package:bloc_test/bloc_test.dart';
import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_accounts/src/data/repositories/local_account_preferences.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements AccountRepository {}

void main() {
  late _MockRepository repository;
  late InMemoryKeyValueStore store;
  late RecordingAnalyticsTracker analytics;

  final accounts = [
    account(id: 'a', balanceMinor: 1000),
    account(id: 'b', type: AccountType.credit, balanceMinor: -400),
  ];

  setUp(() {
    repository = _MockRepository();
    store = InMemoryKeyValueStore();
    analytics = RecordingAnalyticsTracker();
  });

  AccountsCubit build() => AccountsCubit(
    repository: repository,
    preferences: LocalAccountPreferences(store),
    analytics: analytics,
  );

  void stub(Result<List<Account>> result) => when(
    () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  blocTest<AccountsCubit, AccountsState>(
    'load restores the privacy preference then computes net worth',
    build: build,
    setUp: () async {
      await store.write('balances-hidden', true);
      stub(Result.success(accounts));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const AccountsState(status: AccountsStatus.loading),
      const AccountsState(
        status: AccountsStatus.loading,
        balancesHidden: true,
      ),
      AccountsState(
        status: AccountsStatus.success,
        accounts: accounts,
        balancesHidden: true,
        summary: NetWorthSummary(
          total: gbp(600),
          assets: gbp(1000),
          liabilities: gbp(400),
        ),
      ),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'load fails into the failure status when nothing is loaded',
    build: build,
    setUp: () => stub(const Result.failure(NetworkFailure())),
    act: (cubit) => cubit.load(),
    expect: () => [
      const AccountsState(status: AccountsStatus.loading),
      const AccountsState(
        status: AccountsStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'a failed refresh keeps the accounts and records the failure',
    build: build,
    setUp: () => stub(Result.success(accounts)),
    act: (cubit) async {
      await cubit.load();
      stub(const Result.failure(OfflineFailure()));
      await cubit.refresh();
    },
    skip: 2,
    expect: () => [
      isA<AccountsState>().having((s) => s.isRefreshing, 'refreshing', true),
      isA<AccountsState>()
          .having((s) => s.status, 'status', AccountsStatus.success)
          .having((s) => s.accounts, 'accounts', accounts)
          .having((s) => s.failure, 'failure', const OfflineFailure())
          .having((s) => s.isRefreshing, 'refreshing', false),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'toggling privacy persists and is tracked without the amount',
    build: build,
    act: (cubit) => cubit.toggleBalancesHidden(),
    expect: () => [const AccountsState(balancesHidden: true)],
    verify: (_) async {
      expect(await store.read('balances-hidden'), isTrue);
      expect(analytics.events.single.name, 'balances_visibility_changed');
      expect(analytics.events.single.parameters, {'hidden': true});
    },
  );

  test('a slow older request cannot overwrite a newer result', () async {
    final cubit = build();
    var calls = 0;
    when(
      () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async {
      calls++;
      if (calls == 1) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return Result.success([account(id: 'stale')]);
      }
      return Result.success([account(id: 'fresh')]);
    });

    final first = cubit.load();
    final second = cubit.refresh();
    await Future.wait([first, second]);

    expect(cubit.state.accounts.map((a) => a.id), ['fresh']);
    await cubit.close();
  });

  test('byType groups in display order and omits empty types', () {
    final state = AccountsState(accounts: accounts.reversed.toList());
    expect(state.byType.keys, [AccountType.current, AccountType.credit]);
  });
}
