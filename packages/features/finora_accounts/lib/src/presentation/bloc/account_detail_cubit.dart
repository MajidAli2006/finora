import 'package:equatable/equatable.dart';
import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/domain/repositories/account_repository.dart';
import 'package:finora_accounts/src/domain/services/balance_history.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AccountDetailState extends Equatable {
  const AccountDetailState();

  @override
  List<Object?> get props => [];
}

final class AccountDetailLoading extends AccountDetailState {
  const AccountDetailLoading();
}

final class AccountDetailFailed extends AccountDetailState {
  const AccountDetailFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class AccountDetailLoaded extends AccountDetailState {
  const AccountDetailLoaded({
    required this.account,
    this.history = const [],
    this.recent = const [],
    this.isLoadingActivity = false,
    this.activityUnavailable = false,
  });

  final Account account;

  /// Daily closing balances, oldest first; empty until activity loads.
  final List<BalancePoint> history;

  /// Newest transactions, limited by the cubit.
  final List<Transaction> recent;
  final bool isLoadingActivity;

  /// The account loaded but its transactions did not; the page shows the
  /// account anyway with an inline notice.
  final bool activityUnavailable;

  AccountDetailLoaded copyWith({
    List<BalancePoint>? history,
    List<Transaction>? recent,
    bool? isLoadingActivity,
    bool? activityUnavailable,
  }) => AccountDetailLoaded(
    account: account,
    history: history ?? this.history,
    recent: recent ?? this.recent,
    isLoadingActivity: isLoadingActivity ?? this.isLoadingActivity,
    activityUnavailable: activityUnavailable ?? this.activityUnavailable,
  );

  @override
  List<Object?> get props => [
    account,
    history,
    recent,
    isLoadingActivity,
    activityUnavailable,
  ];
}

/// Loads one account, then its recent transactions, and derives the balance
/// series from them. Given the account up front (from the list), the header
/// renders immediately while activity loads.
final class AccountDetailCubit extends Cubit<AccountDetailState> {
  AccountDetailCubit({
    required this._accounts,
    required this._transactions,
    required this._clock,
    required String accountId,
    Account? initial,
    this.historyDays = 30,
    this.recentLimit = 5,
  }) : _id = accountId,
       super(
         initial != null
             ? AccountDetailLoaded(account: initial, isLoadingActivity: true)
             : const AccountDetailLoading(),
       );

  final AccountRepository _accounts;
  final TransactionRepository _transactions;
  final Clock _clock;
  final String _id;
  final int historyDays;
  final int recentLimit;
  CancellationToken? _inFlight;

  Future<void> load() async {
    final current = state;
    if (current is AccountDetailLoaded) {
      await _loadActivity(current);
      return;
    }
    if (current is! AccountDetailLoading) emit(const AccountDetailLoading());
    final token = _replaceToken();
    final result = await _accounts.fetchById(_id, cancelToken: token);
    if (isClosed) return;
    switch (result) {
      case FailureResult(failure: CancelledFailure()):
        return;
      case FailureResult(:final failure):
        emit(AccountDetailFailed(failure));
      case Success(:final value):
        final loaded = AccountDetailLoaded(
          account: value,
          isLoadingActivity: true,
        );
        emit(loaded);
        await _loadActivity(loaded);
    }
  }

  /// Re-fetches activity only; used by the inline retry.
  Future<void> retryActivity() async {
    if (state case final AccountDetailLoaded loaded) {
      emit(
        loaded.copyWith(isLoadingActivity: true, activityUnavailable: false),
      );
      await _loadActivity(loaded);
    }
  }

  Future<void> _loadActivity(AccountDetailLoaded loaded) async {
    final range = DateRange.lastDays(historyDays, now: _clock.now());
    final token = _replaceToken();
    final result = await _transactions.fetchInRange(
      range,
      accountId: loaded.account.id,
      cancelToken: token,
    );
    if (isClosed || state is! AccountDetailLoaded) return;
    switch (result) {
      case FailureResult(failure: CancelledFailure()):
        return;
      case FailureResult():
        emit(
          loaded.copyWith(isLoadingActivity: false, activityUnavailable: true),
        );
      case Success(:final value):
        final newestFirst = value.toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        emit(
          loaded.copyWith(
            history: BalanceHistory.reconstruct(
              currentBalance: loaded.account.balance,
              movements: value.map(
                (t) => BalanceMovement(date: t.date, amount: t.amount),
              ),
              range: range,
            ),
            recent: newestFirst.take(recentLimit).toList(growable: false),
            isLoadingActivity: false,
            activityUnavailable: false,
          ),
        );
    }
  }

  CancellationToken _replaceToken() {
    _inFlight?.cancel();
    return _inFlight = CancellationToken();
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
