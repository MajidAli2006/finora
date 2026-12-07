import 'dart:io';

import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> box;
  late HiveKeyValueStore store;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('finora_storage_test');
    Hive.init(tempDir.path);
  });

  setUp(() async {
    box = await Hive.openBox<dynamic>(
      'test_${DateTime.now().microsecondsSinceEpoch}',
    );
    store = HiveKeyValueStore(box);
  });

  tearDown(() async => box.deleteFromDisk());

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test(
    'persists nested JSON-shaped values and reads them back typed',
    () async {
      await store.write('entry', {
        'storedAt': '2026-01-01T00:00:00.000',
        'value': [
          {
            'id': 'a',
            'amount': 1250,
            'tags': ['x'],
          },
        ],
      });
      final read = await store.read('entry');
      expect(read, isA<Map<String, Object?>>());
      final map = read! as Map<String, Object?>;
      final list = map['value']! as List<Object?>;
      expect(list.first, isA<Map<String, Object?>>());
      expect((list.first! as Map<String, Object?>)['amount'], 1250);
    },
  );

  test(
    'delete, containsKey, keys and clear behave like the contract',
    () async {
      await store.write('a', 1);
      await store.write('b', 2);
      expect(await store.containsKey('a'), isTrue);
      expect(await store.keys(), containsAll(['a', 'b']));
      await store.delete('a');
      expect(await store.read('a'), isNull);
      await store.clear();
      expect(await store.keys(), isEmpty);
    },
  );
}
