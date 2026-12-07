import 'dart:async';

import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/src/domain/entities/dashboard_section.dart';
import 'package:finora_dashboard/src/presentation/bloc/dashboard_state.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads the three overview sections in parallel and tolerates partial
/// failure: the screen is a failure only when nothing could be shown.
///
/// The dashboard composes other features' repositories rather than owning
/// data of its own, so it has no data layer.
final class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required this._accounts,
    required this._preferences,
    required this._transactions,
    required this._goals,
    required this._analytics,
    this.homeCurrency = Currency.gbp,
    this.recentLimit = 5,
    this.goalLimit = 3,
  }) : super(const DashboardState());

  final AccountRepository _accounts;
  final AccountPreferencesRepository _preferences;
  final TransactionRepository _transactions;
  final SavingsGoalRepository _goals;
  final AnalyticsTracker _analytics;
  final Currency homeCurrency;
  final int recentLimit;
  final int goalLimit;

  CancellationToken? _inFlight;
  int _requestNumber = 0;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading));
    await _loadAll();
  }

  Future<void> refresh() async {
    if (state.status != DashboardStatus.success) return load();
    emit(state.copyWith(isRefreshing: true));
    await _loadAll();
  }

  /// Reloads one section without disturbing the others.
  Future<void> retry(DashboardSection section) async {
    if (state.isRetrying(section)) return;
    emit(state.copyWith(retrying: {...state.retrying, section}));
    final request = _requestNumber;
    final token = _inFlight ??= CancellationToken();
    final outcome = await _loadSection(section, token);
    if (isClosed || request != _requestNumber) return;
    emit(
      outcome(state).copyWith(
        retrying: {...state.retrying}..remove(section),
        failedSections: outcome.failed
            ? {...state.failedSections}
            : ({...state.failedSections}..remove(section)),
      ),
    );
  }

  Future<void> toggleBalancesHidden() async {
    final hidden = !state.balancesHidden;
    emit(state.copyWith(balancesHidden: hidden));
    _analytics.track(
      AnalyticsEvent(
        'balances_visibility_changed',
        parameters: {'hidden': hidden, 'surface': 'dashboard'},
      ),
    );
    await _preferences.setBalancesHidden(hidden: hidden);
  }

  Future<void> _loadAll() async {
    final request = ++_requestNumber;
    _inFlight?.cancel();
    final token = _inFlight = CancellationToken();

    final results = await Future.wait([
      for (final section in DashboardSection.values)
        _loadSection(section, token),
      _loadHidden(),
    ]);
    if (isClosed || request != _requestNumber) return;

    // A reload supersedes any section retry that was in flight (its result
    // is dropped by the request number above), so none may stay flagged.
    var next = state.copyWith(isRefreshing: false, retrying: const {});
    final failed = <DashboardSection>{};
    for (final outcome in results) {
      next = outcome(next);
      if (outcome.failed && outcome.section != null) {
        failed.add(outcome.section!);
      }
    }
    final allFailed = failed.length == DashboardSection.values.length;
    emit(
      next.copyWith(
        status: allFailed && state.status != DashboardStatus.success
            ? DashboardStatus.failure
            : DashboardStatus.success,
        failedSections: failed,
      ),
    );
  }

  Future<_SectionOutcome> _loadSection(
    DashboardSection section,
    CancellationToken token,
  ) async {
    switch (section) {
      case DashboardSection.accounts:
        final result = await _accounts.fetchAll(cancelToken: token);
        return _outcome(section, result, (s, accounts) {
          final summary = NetWorthCalculator.summarise(
            accounts,
            currency: homeCurrency,
          );
          return s.copyWith(accounts: accounts, summary: () => summary);
        });
      case DashboardSection.activity:
        final result = await _transactions.fetchPage(
          TransactionFilter.none,
          PageRequest.first(limit: recentLimit),
          cancelToken: token,
        );
        return _outcome(
          section,
          result,
          (s, page) => s.copyWith(recent: page.items),
        );
      case DashboardSection.goals:
        final result = await _goals.fetchAll(cancelToken: token);
        return _outcome(section, result, (s, goals) {
          final active = goals.where((g) => !g.isFunded).toList()
            ..sort(_byDeadline);
          return s.copyWith(goals: active.take(goalLimit).toList());
        });
    }
  }

  Future<_SectionOutcome> _loadHidden() async {
    final hidden = await _preferences.balancesHidden();
    return _SectionOutcome(
      section: null,
      failed: false,
      apply: (s) => s.copyWith(balancesHidden: hidden),
    );
  }

  _SectionOutcome _outcome<T>(
    DashboardSection section,
    Result<T> result,
    DashboardState Function(DashboardState state, T value) onValue,
  ) => switch (result) {
    Success(:final value) => _SectionOutcome(
      section: section,
      failed: false,
      apply: (s) => onValue(s, value),
    ),
    FailureResult() => _SectionOutcome(
      section: section,
      failed: true,
      apply: (s) => s,
    ),
  };

  static int _byDeadline(SavingsGoal a, SavingsGoal b) {
    final ad = a.deadline;
    final bd = b.deadline;
    if (ad == null && bd == null) return a.name.compareTo(b.name);
    if (ad == null) return 1;
    if (bd == null) return -1;
    return ad.compareTo(bd);
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}

/// A section's load result as a pure state transformation, so results can be
/// folded into one emit in whatever order they arrive.
final class _SectionOutcome {
  const _SectionOutcome({
    required this.section,
    required this.failed,
    required this.apply,
  });

  final DashboardSection? section;
  final bool failed;
  final DashboardState Function(DashboardState state) apply;

  DashboardState call(DashboardState state) => apply(state);
}
