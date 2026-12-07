import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';

enum TransactionDirection { all, income, expenses }

/// Query describing which transactions to list. Pure value object; the data
/// layer turns it into fixture filtering or API query parameters.
final class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.accountId,
    this.query = '',
    this.direction = TransactionDirection.all,
    this.categories = const {},
    this.range,
  });

  static const none = TransactionFilter();

  final String? accountId;
  final String query;
  final TransactionDirection direction;
  final Set<TransactionCategory> categories;
  final DateRange? range;

  bool get isEmpty =>
      accountId == null &&
      query.isEmpty &&
      direction == TransactionDirection.all &&
      categories.isEmpty &&
      range == null;

  /// Whether the user narrowed the list beyond the account scope.
  bool get hasUserFilters =>
      query.isNotEmpty ||
      direction != TransactionDirection.all ||
      categories.isNotEmpty;

  bool matches(Transaction transaction) {
    if (accountId != null && transaction.accountId != accountId) return false;
    if (direction == TransactionDirection.income && !transaction.isIncome) {
      return false;
    }
    if (direction == TransactionDirection.expenses && !transaction.isExpense) {
      return false;
    }
    if (categories.isNotEmpty && !categories.contains(transaction.category)) {
      return false;
    }
    if (range != null && !range!.contains(transaction.date)) return false;
    if (query.isNotEmpty) {
      final needle = query.trim().toLowerCase();
      final haystack = '${transaction.merchant} ${transaction.note ?? ''}'
          .toLowerCase();
      if (!haystack.contains(needle)) return false;
    }
    return true;
  }

  TransactionFilter copyWith({
    String? Function()? accountId,
    String? query,
    TransactionDirection? direction,
    Set<TransactionCategory>? categories,
    DateRange? Function()? range,
  }) => TransactionFilter(
    accountId: accountId != null ? accountId() : this.accountId,
    query: query ?? this.query,
    direction: direction ?? this.direction,
    categories: categories ?? this.categories,
    range: range != null ? range() : this.range,
  );

  @override
  List<Object?> get props => [accountId, query, direction, categories, range];
}
