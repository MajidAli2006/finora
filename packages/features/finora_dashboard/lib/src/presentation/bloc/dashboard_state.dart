import 'package:equatable/equatable.dart';
import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_dashboard/src/domain/entities/dashboard_section.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';

enum DashboardStatus { initial, loading, success, failure }

final class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.accounts = const [],
    this.summary,
    this.recent = const [],
    this.goals = const [],
    this.balancesHidden = false,
    this.failedSections = const {},
    this.retrying = const {},
    this.isRefreshing = false,
  });

  final DashboardStatus status;
  final List<Account> accounts;
  final NetWorthSummary? summary;
  final List<Transaction> recent;
  final List<SavingsGoal> goals;
  final bool balancesHidden;

  /// Sections whose last load failed; each renders an inline retry.
  final Set<DashboardSection> failedSections;
  final Set<DashboardSection> retrying;
  final bool isRefreshing;

  bool failed(DashboardSection section) => failedSections.contains(section);

  bool isRetrying(DashboardSection section) => retrying.contains(section);

  DashboardState copyWith({
    DashboardStatus? status,
    List<Account>? accounts,
    NetWorthSummary? Function()? summary,
    List<Transaction>? recent,
    List<SavingsGoal>? goals,
    bool? balancesHidden,
    Set<DashboardSection>? failedSections,
    Set<DashboardSection>? retrying,
    bool? isRefreshing,
  }) => DashboardState(
    status: status ?? this.status,
    accounts: accounts ?? this.accounts,
    summary: summary != null ? summary() : this.summary,
    recent: recent ?? this.recent,
    goals: goals ?? this.goals,
    balancesHidden: balancesHidden ?? this.balancesHidden,
    failedSections: failedSections ?? this.failedSections,
    retrying: retrying ?? this.retrying,
    isRefreshing: isRefreshing ?? this.isRefreshing,
  );

  @override
  List<Object?> get props => [
    status,
    accounts,
    summary,
    recent,
    goals,
    balancesHidden,
    failedSections,
    retrying,
    isRefreshing,
  ];
}
