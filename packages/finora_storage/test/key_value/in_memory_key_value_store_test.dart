import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips values, reports keys and clears', () async {
    final store = InMemoryKeyValueStore();
    await store.write('a', 1);
    await store.write('b', {'x': true});
    expect(await store.read('a'), 1);
    expect(await store.read('b'), {'x': true});
    expect(await store.containsKey('a'), isTrue);
    expect(await store.keys(), containsAll(['a', 'b']));
    await store.delete('a');
    expect(await store.read('a'), isNull);
    await store.clear();
    expect(await store.keys(), isEmpty);
  });
}
