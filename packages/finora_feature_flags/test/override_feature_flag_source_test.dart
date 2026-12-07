import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const flag = FeatureFlag<bool>(
    key: 'a',
    defaultValue: false,
    description: 'd',
  );
  const count = FeatureFlag<int>(key: 'n', defaultValue: 1, description: 'd');

  test('persists overrides and reloads them from storage', () async {
    final store = InMemoryKeyValueStore();
    final source = OverrideFeatureFlagSource(store);
    await source.setOverride(flag, true);
    await source.setOverride(count, 7);

    final reloaded = OverrideFeatureFlagSource(store);
    await reloaded.load();
    expect(reloaded.valueOf(flag), isTrue);
    expect(reloaded.valueOf(count), 7);
    expect(reloaded.hasOverride(flag), isTrue);
    await source.dispose();
    await reloaded.dispose();
  });

  test('ignores stored values of unsupported types', () async {
    final store = InMemoryKeyValueStore({'a': <Object?>[]});
    final source = OverrideFeatureFlagSource(store);
    await source.load();
    expect(source.valueOf(flag), isNull);
    await source.dispose();
  });

  test('clearOverride and clearAll remove values and emit changes', () async {
    final source = OverrideFeatureFlagSource(InMemoryKeyValueStore());
    var changes = 0;
    final sub = source.changes.listen((_) => changes++);
    await source.setOverride(flag, true);
    await source.clearOverride(flag);
    expect(source.valueOf(flag), isNull);
    await source.setOverride(count, 2);
    await source.clearAll();
    expect(source.valueOf(count), isNull);
    await Future<void>.delayed(Duration.zero);
    expect(changes, 4);
    await sub.cancel();
    await source.dispose();
  });
}
