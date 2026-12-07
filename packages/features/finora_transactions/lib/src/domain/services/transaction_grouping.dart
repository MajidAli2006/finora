import 'package:equatable/equatable.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';

/// Transactions of one calendar day with their net movement.
final class TransactionDayGroup extends Equatable {
  const TransactionDayGroup({
    required this.day,
    required this.transactions,
    required this.net,
    required this.hasOtherCurrencies,
  });

  /// Midnight of the day in the transactions' time zone.
  final DateTime day;
  final List<Transaction> transactions;

  /// Net movement of the transactions in the group's currency. Transactions
  /// in any other currency are listed but not added: money is never
  /// converted by guesswork.
  final Money net;

  /// True when at least one transaction was left out of [net] because it is
  /// in another currency, so the header can say the total is partial.
  final bool hasOtherCurrencies;

  @override
  List<Object?> get props => [day, transactions, net, hasOtherCurrencies];
}

/// Pure grouping logic shared by the list page and the detail header.
abstract final class TransactionGrouping {
  /// Groups [transactions] (assumed newest first) by day, preserving order.
  /// Each day's [TransactionDayGroup.net] sums only the amounts in
  /// [currency]; a list that mixes currencies therefore never throws.
  static List<TransactionDayGroup> byDay(
    List<Transaction> transactions, {
    required Currency currency,
  }) {
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in transactions) {
      final d = transaction.date;
      final day = DateTime(d.year, d.month, d.day);
      groups.putIfAbsent(day, () => []).add(transaction);
    }
    return [
      for (final entry in groups.entries)
        TransactionDayGroup(
          day: entry.key,
          transactions: entry.value,
          net: entry.value
              .map((t) => t.amount)
              .where((amount) => amount.currency == currency)
              .sum(currency),
          hasOtherCurrencies: entry.value.any(
            (t) => t.amount.currency != currency,
          ),
        ),
    ];
  }
}
