import 'package:finora_core/finora_core.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Item {
  const _Item(this.id, this.amount);
  final String id;
  final int amount;
}

const _itemConverter = JsonConverter<_Item>(
  toJson: _toJson,
  fromJson: _fromJson,
);

Object? _toJson(_Item item) => {'id': item.id, 'amount': item.amount};

_Item _fromJson(Object? json) {
  final map = json! as Map<String, Object?>;
  return _Item(map['id']! as String, map['amount']! as int);
}

void main() {
  final now = DateTime(2026, 3, 1, 9);
  late InMemoryKeyValueStore kv;
  late CacheStore<List<_Item>> cache;

  setUp(() {
    kv = InMemoryKeyValueStore();
    cache = CacheStore(
      store: kv,
      converter: JsonConverter.listOf(_itemConverter),
      clock: FixedClock(now),
      policy: const CachePolicy(timeToLive: Duration(minutes: 10)),
    );
  });

  test('write then read returns the value with the clock timestamp', () async {
    await cache.write('items', const [_Item('a', 1), _Item('b', 2)]);
    final entry = await cache.read('items');
    expect(entry, isNotNull);
    expect(entry!.storedAt, now);
    expect(entry.value.map((i) => i.id), ['a', 'b']);
  });

  test('readFresh honours the policy using the injected clock', () async {
    await cache.write('items', const [_Item('a', 1)]);
    expect(await cache.readFresh('items'), isNotNull);

    final later = CacheStore<List<_Item>>(
      store: kv,
      converter: JsonConverter.listOf(_itemConverter),
      clock: FixedClock(now.add(const Duration(minutes: 11))),
      policy: const CachePolicy(timeToLive: Duration(minutes: 10)),
    );
    expect(await later.readFresh('items'), isNull);
    expect(
      await later.read('items'),
      isNotNull,
      reason: 'stale is still readable',
    );
  });

  test('a corrupt entry is dropped and reads as absent', () async {
    await kv.write('items', {'storedAt': 'not-a-date', 'value': <Object?>[]});
    expect(await cache.read('items'), isNull);
    expect(await kv.containsKey('items'), isFalse);
  });

  test('read returns null for a missing key or wrong shape', () async {
    expect(await cache.read('missing'), isNull);
    await kv.write('items', 42);
    expect(await cache.read('items'), isNull);
  });

  test('invalidate removes a single key', () async {
    await cache.write('items', const [_Item('a', 1)]);
    await cache.invalidate('items');
    expect(await cache.read('items'), isNull);
  });

  test('clearSessionData empties the store', () async {
    await cache.write('items', const [_Item('a', 1)]);
    await cache.write('more', const [_Item('b', 2)]);
    await cache.clearSessionData();
    expect(await cache.read('items'), isNull);
    expect(await cache.read('more'), isNull);
    expect(await kv.keys(), isEmpty);
  });
}
