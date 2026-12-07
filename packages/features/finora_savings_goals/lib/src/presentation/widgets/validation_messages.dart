import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/services/savings_goal_validator.dart';

/// Localised copy for validation errors the goal forms can produce.
extension GoalValidationMessages on ValidationError {
  String message(SavingsGoalsLocalizations l10n) => switch (this) {
    ValidationError.required => l10n.errorRequired,
    ValidationError.tooLong => l10n.errorTooLong(
      SavingsGoalValidator.maxNameLength,
    ),
    ValidationError.invalidAmount => l10n.errorInvalidAmount,
    ValidationError.amountNotPositive => l10n.errorAmountNotPositive,
    ValidationError.dateNotInFuture => l10n.errorDateNotInFuture,
    // The goal forms have no email or password fields; these never occur.
    ValidationError.invalidEmail ||
    ValidationError.passwordTooShort ||
    ValidationError.passwordNeedsLetterAndDigit ||
    ValidationError.passwordsDoNotMatch => l10n.errorRequired,
  };
}
