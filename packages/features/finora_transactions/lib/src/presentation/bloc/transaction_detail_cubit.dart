import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class TransactionDetailState extends Equatable {
  const TransactionDetailState();

  @override
  List<Object?> get props => [];
}

final class TransactionDetailLoading extends TransactionDetailState {
  const TransactionDetailLoading();
}

final class TransactionDetailLoaded extends TransactionDetailState {
  const TransactionDetailLoaded(this.transaction);

  final Transaction transaction;

  @override
  List<Object?> get props => [transaction];
}

final class TransactionDetailFailed extends TransactionDetailState {
  const TransactionDetailFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Loads one transaction. When the list already has it, the initial value
/// skips the round trip and the page renders instantly.
final class TransactionDetailCubit extends Cubit<TransactionDetailState> {
  TransactionDetailCubit({
    required this._repository,
    required String transactionId,
    Transaction? initial,
  }) : _id = transactionId,
       super(
         initial != null
             ? TransactionDetailLoaded(initial)
             : const TransactionDetailLoading(),
       );

  final TransactionRepository _repository;
  final String _id;

  Future<void> load() async {
    if (state is TransactionDetailLoaded) return;
    if (state is! TransactionDetailLoading) {
      emit(const TransactionDetailLoading());
    }
    final result = await _repository.fetchById(_id);
    if (isClosed) return;
    emit(
      result.fold(TransactionDetailFailed.new, TransactionDetailLoaded.new),
    );
  }
}
