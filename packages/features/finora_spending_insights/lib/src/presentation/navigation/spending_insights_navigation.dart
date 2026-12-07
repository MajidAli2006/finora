import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';

/// Where insights can send the user. The app decides how a category drill-
/// down maps onto the transactions screen.
abstract interface class SpendingInsightsNavigation {
  void openCategoryTransactions(TransactionCategory category, DateRange range);
}
