import 'package:finora_feature_flags/src/feature_flag.dart';

/// Every flag the application knows about. Features reference these
/// constants; nothing else may use a raw key string.
abstract final class FinoraFlags {
  static const biometricUnlock = FeatureFlag<bool>(
    key: 'biometric_unlock',
    defaultValue: true,
    description: 'Offer biometric unlock in security settings and on resume.',
  );

  static const spendingForecast = FeatureFlag<bool>(
    key: 'spending_forecast',
    defaultValue: false,
    description: 'Show the end-of-month spending forecast card in insights.',
  );

  static const savingsGoalSuggestions = FeatureFlag<bool>(
    key: 'savings_goal_suggestions',
    defaultValue: true,
    description: 'Suggest a monthly contribution when creating a goal.',
  );

  static const notificationDigest = FeatureFlag<bool>(
    key: 'notification_digest',
    defaultValue: false,
    description: 'Group older notifications into a daily digest section.',
  );

  static const transactionsPageSize = FeatureFlag<int>(
    key: 'transactions_page_size',
    defaultValue: 25,
    description: 'Items per page in the transaction history.',
  );

  static const all = <FeatureFlag<Object>>[
    biometricUnlock,
    spendingForecast,
    savingsGoalSuggestions,
    notificationDigest,
    transactionsPageSize,
  ];
}
