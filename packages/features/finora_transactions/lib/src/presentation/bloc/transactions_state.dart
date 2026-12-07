import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

enum TransactionsStatus { initial, loading, success, failure }

final class TransactionsState extends Equatable {
  const TransactionsState({
    this.status = TransactionsStatus.initial,
    this.filter = TransactionFilter.none,
    this.items = const [],
    this.nextOffset = 0,
    this.hasMore = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
  });

  final TransactionsStatus status;
  final TransactionFilter filter;
  final List<Transaction> items;
  final int nextOffset;
  final bool hasMore;
  final bool isRefreshing;
  final bool isLoadingMore;

  /// Failure of the initial load; the list is empty when this is set.
  final Failure? failure;

  /// Failure of a "load more"; the list keeps what it had.
  final Failure? loadMoreFailure;

  bool get isEmpty => status == TransactionsStatus.success && items.isEmpty;

  TransactionsState copyWith({
    TransactionsStatus? status,
    TransactionFilter? filter,
    List<Transaction>? items,
    int? nextOffset,
    bool? hasMore,
    bool? isRefreshing,
    bool? isLoadingMore,
    Failure? Function()? failure,
    Failure? Function()? loadMoreFailure,
  }) => TransactionsState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    items: items ?? this.items,
    nextOffset: nextOffset ?? this.nextOffset,
    hasMore: hasMore ?? this.hasMore,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    failure: failure != null ? failure() : this.failure,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    items,
    nextOffset,
    hasMore,
    isRefreshing,
    isLoadingMore,
    failure,
    loadMoreFailure,
  ];
}
