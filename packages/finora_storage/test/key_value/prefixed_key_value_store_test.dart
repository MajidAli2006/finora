import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryKeyValueStore shared;
  late PrefixedKeyValueStore alice;
  late PrefixedKeyValueStore bob;

  setUp(() {
    shared = InMemoryKeyValueStore();
    alice = PrefixedKeyValueStore(delegate: shared, prefix: 'user-alice');
    bob = PrefixedKeyValueStore(delegate: shared, prefix: 'user-bob');
  });

  test('isolates keys between prefixes', () async {
    await alice.write('balance', 10);
    await bob.write('balance', 20);
    expect(await alice.read('balance'), 10);
    expect(await bob.read('balance'), 20);
    expect(await alice.keys(), ['balance']);
  });

  test('clear removes only the prefixed keys', () async {
    await alice.write('balance', 10);
    await bob.write('balance', 20);
    await shared.write('global', 'kept');
    await alice.clear();
    expect(await alice.containsKey('balance'), isFalse);
    expect(await bob.read('balance'), 20);
    expect(await shared.read('global'), 'kept');
  });
}
