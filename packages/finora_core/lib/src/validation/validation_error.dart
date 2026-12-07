/// Codes for input validation. The presentation layer maps each to a
/// localised message; the domain never produces user-facing text.
enum ValidationError {
  required,
  invalidEmail,
  passwordTooShort,
  passwordNeedsLetterAndDigit,
  passwordsDoNotMatch,
  invalidAmount,
  amountNotPositive,
  dateNotInFuture,
  tooLong,
}
