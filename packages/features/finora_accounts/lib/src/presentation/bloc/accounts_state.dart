import 'package:equatable/equatable.dart';
import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/domain/entities/account_type.dart';
import 'package:finora_accounts/src/domain/services/net_worth_calculator.dart';
import 'package:finora_core/finora_core.dart';

enum AccountsStatus { initial, loading, success, failure }

final class AccountsState extends Equatable {
  const AccountsState({
    this.status = AccountsStatus.initial,
    this.accounts = const [],
    this.summary,
    this.balancesHidden = false,
    this.isRefreshing = false,
    this.failure,
  });

  final AccountsStatus status;
  final List<Account> accounts;

  /// Null until the first successful load.
  final NetWorthSummary? summary;

  /// Privacy mode: amounts render masked.
  final bool balancesHidden;
  final bool isRefreshing;

  /// The most recent failure; kept alongside stale data after a refresh
  /// fails so the page can show both.
  final Failure? failure;

  /// Accounts grouped in display order, omitting empty groups.
  Map<AccountType, List<Account>> get byType => {
    for (final type in AccountType.values)
      if (accounts.where((a) => a.type == type).toList() case final group
          when group.isNotEmpty)
        type: group,
  };

  AccountsState copyWith({
    AccountsStatus? status,
    List<Account>? accounts,
    NetWorthSummary? Function()? summary,
    bool? balancesHidden,
    bool? isRefreshing,
    Failure? Function()? failure,
  }) => AccountsState(
    status: status ?? this.status,
    accounts: accounts ?? this.accounts,
    summary: summary != null ? summary() : this.summary,
    balancesHidden: balancesHidden ?? this.balancesHidden,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    accounts,
    summary,
    balancesHidden,
    isRefreshing,
    failure,
  ];
}
