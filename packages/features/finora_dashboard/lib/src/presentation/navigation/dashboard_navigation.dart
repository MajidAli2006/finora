import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';

/// Everywhere the overview can send the user. Implemented by the app's
/// router so the dashboard never depends on route names.
abstract interface class DashboardNavigation {
  void openAccounts();

  void openAccount(Account account);

  void openTransactions();

  void openTransaction(Transaction transaction);

  void openGoals();

  void openGoal(SavingsGoal goal);

  void openInsights();

  void openNotifications();

  void openSettings();
}
