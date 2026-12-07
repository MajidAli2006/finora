import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';

final class CategorySpend extends Equatable {
  const CategorySpend({
    required this.category,
    required this.total,
    required this.share,
  });

  final TransactionCategory category;

  /// Positive magnitude spent in this category.
  final Money total;

  /// Fraction of total spending, 0..1.
  final double share;

  @override
  List<Object?> get props => [category, total, share];
}

final class MerchantSpend extends Equatable {
  const MerchantSpend({
    required this.merchant,
    required this.total,
    required this.count,
  });

  final String merchant;
  final Money total;
  final int count;

  @override
  List<Object?> get props => [merchant, total, count];
}

final class DailySpend extends Equatable {
  const DailySpend({required this.day, required this.total});

  final DateTime day;
  final Money total;

  @override
  List<Object?> get props => [day, total];
}

/// Everything the insights screen shows for one period.
final class SpendingSummary extends Equatable {
  const SpendingSummary({
    required this.range,
    required this.currency,
    required this.totalSpent,
    required this.totalIncome,
    required this.byCategory,
    required this.topMerchants,
    required this.dailySpend,
    required this.transactionCount,
  });

  factory SpendingSummary.empty(DateRange range, Currency currency) =>
      SpendingSummary(
        range: range,
        currency: currency,
        totalSpent: Money.zero(currency),
        totalIncome: Money.zero(currency),
        byCategory: const [],
        topMerchants: const [],
        dailySpend: const [],
        transactionCount: 0,
      );

  final DateRange range;
  final Currency currency;

  /// Positive magnitude of all expenses (transfers excluded).
  final Money totalSpent;
  final Money totalIncome;

  /// Largest first.
  final List<CategorySpend> byCategory;

  /// Largest first, at most a handful.
  final List<MerchantSpend> topMerchants;

  /// One entry per calendar day in the range, oldest first, zero-filled.
  final List<DailySpend> dailySpend;
  final int transactionCount;

  bool get isEmpty => transactionCount == 0;

  int get dayCount => dailySpend.length;

  /// Spending spread across every day of the range, including quiet ones.
  Money get averagePerDay =>
      dayCount == 0 ? Money.zero(currency) : totalSpent * (1 / dayCount);

  Money get net => totalIncome - totalSpent;

  /// Share of income kept, 0..1. Null without income so the UI can say so
  /// rather than show a misleading figure.
  double? get savingsRate => totalIncome.isPositive
      ? (net.minorUnits / totalIncome.minorUnits).clamp(-1.0, 1.0)
      : null;

  @override
  List<Object?> get props => [
    range,
    currency,
    totalSpent,
    totalIncome,
    byCategory,
    topMerchants,
    dailySpend,
    transactionCount,
  ];
}
