import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_period.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';

enum SpendingInsightsStatus { initial, loading, success, failure }

final class SpendingInsightsState extends Equatable {
  const SpendingInsightsState({
    this.status = SpendingInsightsStatus.initial,
    this.period = SpendingPeriod.thisMonth,
    this.summary,
    this.previous,
    this.selectedCategory,
    this.isRefreshing = false,
    this.failure,
  });

  final SpendingInsightsStatus status;
  final SpendingPeriod period;
  final SpendingSummary? summary;

  /// The period of equal length just before [summary], for comparisons.
  final SpendingSummary? previous;

  /// Index into `summary.byCategory`, or null for the whole.
  final int? selectedCategory;
  final bool isRefreshing;
  final Failure? failure;

  CategorySpend? get selected {
    final index = selectedCategory;
    final categories = summary?.byCategory;
    if (index == null || categories == null || index >= categories.length) {
      return null;
    }
    return categories[index];
  }

  /// Signed change in spending against the previous period, or null when
  /// there is nothing to compare with.
  Money? get spentChange {
    final current = summary;
    final before = previous;
    if (current == null || before == null) return null;
    return current.totalSpent - before.totalSpent;
  }

  SpendingInsightsState copyWith({
    SpendingInsightsStatus? status,
    SpendingPeriod? period,
    SpendingSummary? Function()? summary,
    SpendingSummary? Function()? previous,
    int? Function()? selectedCategory,
    bool? isRefreshing,
    Failure? Function()? failure,
  }) => SpendingInsightsState(
    status: status ?? this.status,
    period: period ?? this.period,
    summary: summary != null ? summary() : this.summary,
    previous: previous != null ? previous() : this.previous,
    selectedCategory: selectedCategory != null
        ? selectedCategory()
        : this.selectedCategory,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    summary,
    previous,
    selectedCategory,
    isRefreshing,
    failure,
  ];
}
