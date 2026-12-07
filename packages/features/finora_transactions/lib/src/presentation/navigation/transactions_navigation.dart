import 'package:finora_transactions/src/domain/entities/transaction.dart';

/// Routes the transactions feature needs. The app implements this over its
/// router; the feature never imports a routing library.
abstract interface class TransactionsNavigation {
  void openTransaction(Transaction transaction);
}
