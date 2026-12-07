import 'package:finora_accounts/src/data/repositories/local_account_preferences.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to visible and persists the toggle', () async {
    final store = InMemoryKeyValueStore();
    final preferences = LocalAccountPreferences(store);
    expect(await preferences.balancesHidden(), isFalse);

    await preferences.setBalancesHidden(hidden: true);
    expect(await LocalAccountPreferences(store).balancesHidden(), isTrue);
  });
}
