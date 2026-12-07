import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction_category.dart';

enum TransactionStatus { pending, cleared }

/// A money movement on an account. [amount] is signed: negative leaves the
/// account, positive arrives.
final class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.accountId,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.date,
    required this.status,
    this.note,
  });

  final String id;
  final String accountId;
  final String merchant;
  final TransactionCategory category;
  final Money amount;
  final DateTime date;
  final TransactionStatus status;
  final String? note;

  bool get isExpense => amount.isNegative;

  bool get isIncome => amount.isPositive;

  bool get isPending => status == TransactionStatus.pending;

  @override
  List<Object?> get props => [
    id,
    accountId,
    merchant,
    category,
    amount,
    date,
    status,
    note,
  ];
}
