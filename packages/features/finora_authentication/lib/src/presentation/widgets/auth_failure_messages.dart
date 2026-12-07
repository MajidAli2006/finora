import 'package:finora_authentication/l10n/generated/authentication_localizations.dart';
import 'package:finora_core/finora_core.dart';

/// User-facing copy for auth failures and validation errors.
extension AuthFailureMessages on Failure {
  String authMessage(AuthenticationLocalizations l10n) => switch (this) {
    UnauthorizedFailure() => l10n.failureInvalidCredentials,
    ServerFailure(statusCode: 409) => l10n.failureEmailInUse,
    OfflineFailure() => l10n.failureOffline,
    _ => l10n.failureGeneric,
  };
}

extension AuthValidationMessages on ValidationError {
  String authMessage(AuthenticationLocalizations l10n) => switch (this) {
    ValidationError.required => l10n.errorRequired,
    ValidationError.invalidEmail => l10n.errorInvalidEmail,
    ValidationError.passwordTooShort => l10n.errorPasswordTooShort(
      InputValidators.minPasswordLength,
    ),
    ValidationError.passwordNeedsLetterAndDigit =>
      l10n.errorPasswordNeedsLetterAndDigit,
    ValidationError.passwordsDoNotMatch => l10n.errorPasswordsDoNotMatch,
    ValidationError.tooLong => l10n.errorTooLong(60),
    // Amount and date rules belong to other forms.
    ValidationError.invalidAmount ||
    ValidationError.amountNotPositive ||
    ValidationError.dateNotInFuture => l10n.errorRequired,
  };
}
