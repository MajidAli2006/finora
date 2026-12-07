import 'package:finora_core/finora_core.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';

/// Per-environment flag values, the layer below remote config and above the
/// flag's own default.
abstract final class FlagDefaults {
  static FeatureFlagSource forEnvironment(AppEnvironment environment) =>
      StaticFeatureFlagSource(switch (environment.flavor) {
        EnvironmentFlavor.demo || EnvironmentFlavor.development => {
          FinoraFlags.biometricUnlock.key: true,
          FinoraFlags.spendingForecast.key: true,
          FinoraFlags.savingsGoalSuggestions.key: true,
          FinoraFlags.notificationDigest.key: true,
        },
        EnvironmentFlavor.production => {
          FinoraFlags.biometricUnlock.key: true,
          FinoraFlags.spendingForecast.key: false,
          FinoraFlags.savingsGoalSuggestions.key: true,
          FinoraFlags.notificationDigest.key: true,
        },
      });
}
