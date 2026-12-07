import 'package:finora_accounts/src/domain/repositories/account_preferences_repository.dart';
import 'package:finora_accounts/src/domain/repositories/account_repository.dart';
import 'package:finora_accounts/src/domain/services/net_worth_calculator.dart';
import 'package:finora_accounts/src/presentation/bloc/accounts_state.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Drives the accounts overview.
///
/// Only one request is in flight at a time: a newer load cancels the older
/// request's token and a stale result that still arrives is ignored by
/// comparing request numbers, so a slow refresh can never overwrite a
/// faster, newer one.
final class AccountsCubit extends Cubit<AccountsState> {
  AccountsCubit({
    required this._repository,
    required this._preferences,
    required this._analytics,
    this.homeCurrency = Currency.gbp,
  }) : super(const AccountsState());

  final AccountRepository _repository;
  final AccountPreferencesRepository _preferences;
  final AnalyticsTracker _analytics;

  /// Net worth is reported in this currency; see [NetWorthCalculator].
  final Currency homeCurrency;

  CancellationToken? _inFlight;
  int _requestNumber = 0;

  Future<void> load() async {
    emit(state.copyWith(status: AccountsStatus.loading, failure: () => null));
    final hidden = await _preferences.balancesHidden();
    if (isClosed) return;
    emit(state.copyWith(balancesHidden: hidden));
    await _fetch();
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    await _fetch();
  }

  Future<void> toggleBalancesHidden() async {
    final hidden = !state.balancesHidden;
    emit(state.copyWith(balancesHidden: hidden));
    _analytics.track(
      AnalyticsEvent(
        'balances_visibility_changed',
        parameters: {
          'hidden': hidden,
        },
      ),
    );
    await _preferences.setBalancesHidden(hidden: hidden);
  }

  Future<void> _fetch() async {
    _inFlight?.cancel();
    final token = _inFlight = CancellationToken();
    final request = ++_requestNumber;
    final result = await _repository.fetchAll(cancelToken: token);
    if (isClosed || request != _requestNumber) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AccountsStatus.success,
            accounts: value,
            summary: () => NetWorthCalculator.summarise(
              value,
              currency: homeCurrency,
            ),
            isRefreshing: false,
            failure: () => null,
          ),
        );
      case FailureResult(failure: CancelledFailure()):
        break;
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: state.accounts.isEmpty
                ? AccountsStatus.failure
                : AccountsStatus.success,
            isRefreshing: false,
            failure: () => failure,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
