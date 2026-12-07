import 'dart:async';

import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_app/src/navigation/app_routes.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:go_router/go_router.dart';

/// The single place where feature navigation contracts meet route paths.
/// Features ask for outcomes ("open this goal"); only this class knows URLs.
final class AppNavigator
    implements
        AuthNavigation,
        DashboardNavigation,
        AccountsNavigation,
        TransactionsNavigation,
        SpendingInsightsNavigation,
        SavingsGoalsNavigation,
        NotificationsNavigation,
        SettingsNavigation {
  const AppNavigator(this._router);

  final GoRouter _router;

  @override
  void openSignIn() => unawaited(_router.push(AppRoutes.signIn));

  @override
  void openRegister() => unawaited(_router.push(AppRoutes.register));

  @override
  void openAccounts() => _router.go(AppRoutes.accounts);

  @override
  void openAccount(Account account) =>
      _router.push(AppRoutes.account(account.id), extra: account);

  @override
  void openAccountTransactions(Account account) =>
      _router.push(AppRoutes.accountTransactions(account.id), extra: account);

  @override
  void openTransactions() =>
      unawaited(_router.push(AppRoutes.homeTransactions));

  @override
  void openTransaction(Transaction transaction) =>
      _router.push(AppRoutes.transaction(transaction.id), extra: transaction);

  @override
  void openCategoryTransactions(
    TransactionCategory category,
    DateRange range,
  ) => unawaited(
    _router.push(
      Uri(
        path: AppRoutes.homeTransactions,
        queryParameters: {
          'category': category.name,
          'from': range.start.toIso8601String(),
          'to': range.end.toIso8601String(),
        },
      ).toString(),
    ),
  );

  @override
  void openGoals() => _router.go(AppRoutes.goals);

  @override
  void openGoal(SavingsGoal goal) =>
      _router.push(AppRoutes.goal(goal.id), extra: goal);

  @override
  void closeGoal() => _router.pop();

  @override
  void openInsights() => _router.go(AppRoutes.insights);

  @override
  void openNotifications() =>
      unawaited(_router.push(AppRoutes.homeNotifications));

  @override
  void openNotification(AppNotification notification) {
    final reference = notification.referenceId;
    if (reference == null) return;
    switch (notification.type) {
      case NotificationType.goal:
        unawaited(_router.push(AppRoutes.goal(reference)));
      case NotificationType.transaction:
        unawaited(_router.push(AppRoutes.transaction(reference)));
      case NotificationType.budget:
        _router.go(AppRoutes.insights);
      case NotificationType.security:
        unawaited(_router.push(AppRoutes.homeSettings));
      case NotificationType.system:
        break;
    }
  }

  @override
  void openSettings() => unawaited(_router.push(AppRoutes.homeSettings));

  @override
  void openFeatureFlags() =>
      unawaited(_router.push(AppRoutes.homeFeatureFlags));
}
