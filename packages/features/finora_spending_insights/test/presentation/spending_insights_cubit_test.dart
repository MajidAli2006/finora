import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockTransactions extends Mock implements TransactionRepository {}

void main() {
  late _MockTransactions transactions;
  late RecordingAnalyticsTracker analytics;

  setUpAll(() => registerFallbackValue(DateRange.month(clock.now())));

  setUp(() {
    transactions = _MockTransactions();
    analytics = RecordingAnalyticsTracker();
  });

  SpendingInsightsCubit build() => SpendingInsightsCubit(
    transactions: transactions,
    analytics: analytics,
    clock: clock,
  );

  void stubAll(Result<List<Transaction>> result) => when(
    () => transactions.fetchInRange(
      any(),
      cancelToken: any(named: 'cancelToken'),
    ),
  ).thenAnswer((_) async => result);

  blocTest<SpendingInsightsCubit, SpendingInsightsState>(
    'load analyses the period and the one before it',
    build: build,
    setUp: () => stubAll(Result.success(juneTransactions)),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SpendingInsightsState(status: SpendingInsightsStatus.loading),
      isA<SpendingInsightsState>()
          .having((s) => s.status, 'status', SpendingInsightsStatus.success)
          .having((s) => s.summary?.totalSpent, 'spent', gbp(12500))
          .having(
            (s) => s.previous?.range,
            'previous',
            DateRange.month(DateTime(2026, 5)),
          )
          .having((s) => s.spentChange, 'change', gbp(12500)),
    ],
    verify: (_) => verify(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).called(2),
  );

  blocTest<SpendingInsightsCubit, SpendingInsightsState>(
    'a failed load with nothing shown is a failure state',
    build: build,
    setUp: () => stubAll(const Result.failure(OfflineFailure())),
    act: (cubit) => cubit.load(),
    expect: () => [
      const SpendingInsightsState(status: SpendingInsightsStatus.loading),
      const SpendingInsightsState(
        status: SpendingInsightsStatus.failure,
        failure: OfflineFailure(),
      ),
    ],
  );

  blocTest<SpendingInsightsCubit, SpendingInsightsState>(
    'changing period cancels the stale request and keeps the newest result',
    build: build,
    setUp: () {
      when(
        () => transactions.fetchInRange(
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((invocation) {
        final range = invocation.positionalArguments.first as DateRange;
        final token =
            invocation.namedArguments[#cancelToken] as CancellationToken;
        // The June request is slow and only resolves once cancelled, the
        // way a real cancelled request does; everything else is instant.
        if (range == DateRange.month(clock.now())) {
          return token.whenCancelled.then(
            (_) => const Result<List<Transaction>>.failure(CancelledFailure()),
          );
        }
        return Future.value(Result.success(juneTransactions));
      });
    },
    act: (cubit) async {
      unawaited(cubit.load());
      await cubit.changePeriod(SpendingPeriod.lastMonth);
    },
    expect: () => [
      const SpendingInsightsState(status: SpendingInsightsStatus.loading),
      const SpendingInsightsState(
        status: SpendingInsightsStatus.loading,
        period: SpendingPeriod.lastMonth,
      ),
      isA<SpendingInsightsState>()
          .having((s) => s.status, 'status', SpendingInsightsStatus.success)
          .having((s) => s.period, 'period', SpendingPeriod.lastMonth)
          .having(
            (s) => s.summary?.range,
            'range',
            DateRange.month(DateTime(2026, 5)),
          ),
    ],
    verify: (_) => expect(
      analytics.events.single.parameters,
      {'period': 'lastMonth'},
    ),
  );

  blocTest<SpendingInsightsCubit, SpendingInsightsState>(
    'selecting a category toggles and is tracked',
    build: build,
    setUp: () => stubAll(Result.success(juneTransactions)),
    act: (cubit) async {
      await cubit.load();
      cubit
        ..selectCategory(1)
        ..selectCategory(1);
    },
    skip: 2,
    expect: () => [
      isA<SpendingInsightsState>().having(
        (s) => s.selected?.category,
        'sel',
        TransactionCategory.dining,
      ),
      isA<SpendingInsightsState>().having((s) => s.selected, 'sel', isNull),
    ],
    verify: (_) => expect(
      analytics.events.single.parameters,
      {'category': 'dining'},
    ),
  );

  blocTest<SpendingInsightsCubit, SpendingInsightsState>(
    'refresh keeps the current summary visible if it fails',
    build: build,
    setUp: () => stubAll(Result.success(juneTransactions)),
    act: (cubit) async {
      await cubit.load();
      stubAll(const Result.failure(NetworkFailure()));
      await cubit.refresh();
    },
    skip: 2,
    expect: () => [
      isA<SpendingInsightsState>().having((s) => s.isRefreshing, 'r', true),
      isA<SpendingInsightsState>()
          .having((s) => s.status, 'status', SpendingInsightsStatus.success)
          .having((s) => s.summary, 'summary', isNotNull)
          .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
    ],
  );
}
