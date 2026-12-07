/// Device-local display preferences for the accounts screens.
abstract interface class AccountPreferencesRepository {
  /// Whether balances are masked on screen (privacy mode).
  Future<bool> balancesHidden();

  Future<void> setBalancesHidden({required bool hidden});
}
