import 'dart:convert';

import 'package:finora_storage/finora_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeBundle extends CachingAssetBundle {
  final Map<String, String> files = {};
  final List<String> requested = [];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final content = files[key];
    if (content == null) throw StateError('missing $key');
    return ByteData.sublistView(utf8.encode(content));
  }
}

void main() {
  test(
    'AssetFixtureReader resolves the packaged asset path and parses JSON',
    () async {
      final bundle = _FakeBundle()
        ..files['packages/finora_transactions/assets/fixtures/a.json'] =
            '[1,2]';
      const name = 'finora_transactions';
      final reader = AssetFixtureReader(package: name, bundle: bundle);
      expect(await reader.read('a.json'), [1, 2]);
      expect(
        bundle.requested.single,
        contains('packages/$name/assets/fixtures/a.json'),
      );
    },
  );

  test('MapFixtureReader returns fixtures and rejects unknown names', () async {
    const reader = MapFixtureReader({'x.json': 1});
    expect(await reader.read('x.json'), 1);
    expect(() => reader.read('y.json'), throwsStateError);
  });
}
