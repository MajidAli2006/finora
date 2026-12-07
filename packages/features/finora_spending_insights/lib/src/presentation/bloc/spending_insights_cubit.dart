import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_period.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_spending_insights/src/domain/services/spending_analyzer.dart';
import 'package:finora_spending_insights/src/presentation/bloc/spending_insights_state.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads the chosen period and the one before it, then analyses both.
///
/// Changing period while a load is in flight cancels the older request and
/// ignores its result if it still arrives, so the screen never shows one
/// period's chart under another period's label.
final class SpendingInsightsCubit extends Cubit<SpendingInsightsState> {
  SpendingInsightsCubit({
    required this._transactions,
    required this._analytics,
    required this._clock,
    this.homeCurrency = Currency.gbp,
    SpendingPeriod initialPeriod = SpendingPeriod.thisMonth,
  }) : super(SpendingInsightsState(period: initialPeriod));

  final TransactionRepository _transactions;
  final AnalyticsTracker _analytics;
  final Clock _clock;
  final Currency homeCurrency;

  CancellationToken? _inFlight;
  int _requestNumber = 0;

  Future<void> load() {
    emit(
      state.copyWith(
        status: SpendingInsightsStatus.loading,
        failure: () => null,
      ),
    );
    return _fetch(state.period);
  }

  Future<void> refresh() {
    if (state.status != SpendingInsightsStatus.success) return load();
    emit(state.copyWith(isRefreshing: true, failure: () => null));
    return _fetch(state.period);
  }

  Future<void> changePeriod(SpendingPeriod period) {
    if (period == state.period) return Future.value();
    _analytics.track(
      AnalyticsEvent(
        'insights_period_changed',
        parameters: {'period': period.name},
      ),
    );
    emit(
      state.copyWith(
        status: SpendingInsightsStatus.loading,
        period: period,
        summary: () => null,
        previous: () => null,
        selectedCategory: () => null,
        failure: () => null,
      ),
    );
    return _fetch(period);
  }

  /// Toggles the category highlight; tapping the selected one clears it.
  void selectCategory(int? index) {
    final next = index == state.selectedCategory ? null : index;
    if (next != null) {
      final category = state.summary?.byCategory[next].category;
      _analytics.track(
        AnalyticsEvent(
          'insights_category_selected',
          parameters: {'category': category?.name ?? 'unknown'},
        ),
      );
    }
    emit(state.copyWith(selectedCategory: () => next));
  }

  Future<void> _fetch(SpendingPeriod period) async {
    final request = ++_requestNumber;
    _inFlight?.cancel();
    final token = _inFlight = CancellationToken();
    final now = _clock.now();
    final range = period.range(now: now);
    final before = period.previousRange(now: now);

    final results = await Future.wait([
      _transactions.fetchInRange(range, cancelToken: token),
      _transactions.fetchInRange(before, cancelToken: token),
    ]);
    if (isClosed || request != _requestNumber) return;

    final failure = results
        .map((r) => r.failureOrNull)
        .whereType<Failure>()
        .firstOrNull;
    if (failure is CancelledFailure) return;
    if (failure != null) {
      emit(
        state.copyWith(
          status: state.summary == null
              ? SpendingInsightsStatus.failure
              : SpendingInsightsStatus.success,
          isRefreshing: false,
          failure: () => failure,
        ),
      );
      return;
    }

    SpendingSummary analyse(Result<List<Transaction>> r, DateRange window) =>
        SpendingAnalyzer.analyse(
          r.valueOrNull ?? const [],
          range: window,
          currency: homeCurrency,
        );
    emit(
      state.copyWith(
        status: SpendingInsightsStatus.success,
        summary: () => analyse(results[0], range),
        previous: () => analyse(results[1], before),
        isRefreshing: false,
        failure: () => null,
      ),
    );
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
