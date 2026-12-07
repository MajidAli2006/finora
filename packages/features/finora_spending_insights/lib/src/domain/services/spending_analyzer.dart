import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_transactions/finora_transactions.dart';

/// Turns a window of transactions into a [SpendingSummary]. Pure and
/// synchronous, so every rule here is unit-testable without a repository.
abstract final class SpendingAnalyzer {
  static const topMerchantLimit = 5;

  /// Transactions outside [range], in another currency, or that merely move
  /// money between the user's own accounts are ignored. Pending items count:
  /// the money is as good as gone.
  static SpendingSummary analyse(
    Iterable<Transaction> transactions, {
    required DateRange range,
    required Currency currency,
  }) {
    final relevant = transactions
        .where(
          (t) =>
              t.amount.currency == currency &&
              range.contains(t.date) &&
              t.category != TransactionCategory.transfer,
        )
        .toList();

    final expenses = relevant.where((t) => t.isExpense).toList();
    final totalSpent = expenses.map((t) => t.amount.abs).sum(currency);
    final totalIncome = relevant
        .where((t) => t.isIncome)
        .map((t) => t.amount)
        .sum(currency);

    return SpendingSummary(
      range: range,
      currency: currency,
      totalSpent: totalSpent,
      totalIncome: totalIncome,
      byCategory: _byCategory(expenses, totalSpent, currency),
      topMerchants: _topMerchants(expenses, currency),
      dailySpend: _daily(expenses, range, currency),
      transactionCount: relevant.length,
    );
  }

  static List<CategorySpend> _byCategory(
    List<Transaction> expenses,
    Money totalSpent,
    Currency currency,
  ) {
    final totals = <TransactionCategory, Money>{};
    for (final t in expenses) {
      totals.update(
        t.category,
        (sum) => sum + t.amount.abs,
        ifAbsent: () => t.amount.abs,
      );
    }
    final result =
        totals.entries
            .map(
              (e) => CategorySpend(
                category: e.key,
                total: e.value,
                share: e.value.ratioOf(totalSpent),
              ),
            )
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));
    return result;
  }

  static List<MerchantSpend> _topMerchants(
    List<Transaction> expenses,
    Currency currency,
  ) {
    final totals = <String, ({Money total, int count})>{};
    for (final t in expenses) {
      totals.update(
        t.merchant,
        (v) => (total: v.total + t.amount.abs, count: v.count + 1),
        ifAbsent: () => (total: t.amount.abs, count: 1),
      );
    }
    final result =
        totals.entries
            .map(
              (e) => MerchantSpend(
                merchant: e.key,
                total: e.value.total,
                count: e.value.count,
              ),
            )
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));
    return result.take(topMerchantLimit).toList();
  }

  static List<DailySpend> _daily(
    List<Transaction> expenses,
    DateRange range,
    Currency currency,
  ) {
    final perDay = <DateTime, Money>{};
    for (final t in expenses) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      perDay.update(
        day,
        (sum) => sum + t.amount.abs,
        ifAbsent: () => t.amount.abs,
      );
    }
    final days = <DailySpend>[];
    var cursor = DateTime(range.start.year, range.start.month, range.start.day);
    while (cursor.isBefore(range.end)) {
      days.add(
        DailySpend(day: cursor, total: perDay[cursor] ?? Money.zero(currency)),
      );
      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }
    return days;
  }
}
