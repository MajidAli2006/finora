import 'package:equatable/equatable.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';

sealed class TransactionsEvent extends Equatable {
  const TransactionsEvent();

  @override
  List<Object?> get props => [];
}

/// Initial load, or a full reload after a failure.
final class TransactionsStarted extends TransactionsEvent {
  const TransactionsStarted();
}

/// Pull-to-refresh: reloads the first page while keeping the current list.
final class TransactionsRefreshed extends TransactionsEvent {
  const TransactionsRefreshed();
}

final class TransactionsNextPageRequested extends TransactionsEvent {
  const TransactionsNextPageRequested();
}

final class TransactionsQueryChanged extends TransactionsEvent {
  const TransactionsQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TransactionsDirectionChanged extends TransactionsEvent {
  const TransactionsDirectionChanged(this.direction);

  final TransactionDirection direction;

  @override
  List<Object?> get props => [direction];
}

final class TransactionsCategoryToggled extends TransactionsEvent {
  const TransactionsCategoryToggled(this.category);

  final TransactionCategory category;

  @override
  List<Object?> get props => [category];
}

final class TransactionsFiltersCleared extends TransactionsEvent {
  const TransactionsFiltersCleared();
}
