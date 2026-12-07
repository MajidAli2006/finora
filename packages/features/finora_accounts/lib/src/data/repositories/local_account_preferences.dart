import 'package:finora_accounts/src/domain/repositories/account_preferences_repository.dart';
import 'package:finora_storage/finora_storage.dart';

/// Preferences live on the device only; they are not synced to a server.
final class LocalAccountPreferences implements AccountPreferencesRepository {
  const LocalAccountPreferences(this._store);

  static const _hiddenKey = 'balances-hidden';

  final KeyValueStore _store;

  @override
  Future<bool> balancesHidden() async => await _store.read(_hiddenKey) == true;

  @override
  Future<void> setBalancesHidden({required bool hidden}) =>
      _store.write(_hiddenKey, hidden);
}
