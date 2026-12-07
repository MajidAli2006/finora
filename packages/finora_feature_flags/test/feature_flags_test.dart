import 'dart:async';

import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeRemote implements FeatureFlagSource {
  _FakeRemote(this.values);
  final Map<String, Object> values;
  final controller = StreamController<void>.broadcast();
  int loads = 0;

  @override
  Future<void> load() async => loads++;

  @override
  T? valueOf<T extends Object>(FeatureFlag<T> flag) {
    final value = values[flag.key];
    return value is T ? value : null;
  }

  @override
  Stream<void> get changes => controller.stream;
}

void main() {
  const flag = FeatureFlag<bool>(
    key: 'f',
    defaultValue: false,
    description: 'd',
  );
  const size = FeatureFlag<int>(
    key: 'size',
    defaultValue: 10,
    description: 'd',
  );

  test('falls back to the flag default when no layer has an opinion', () {
    final flags = FeatureFlags(registry: const [flag]);
    expect(flags.isEnabled(flag), isFalse);
    expect(flags.resolve(flag).origin, FlagValueOrigin.flagDefault);
  });

  test(
    'layers resolve in order: override, remote, environment, default',
    () async {
      final overrides = OverrideFeatureFlagSource(InMemoryKeyValueStore());
      final remote = _FakeRemote({'f': false});
      final flags = FeatureFlags(
        registry: const [flag],
        overrides: overrides,
        remote: remote,
        environment: const StaticFeatureFlagSource({'f': true}),
      );
      await flags.load();
      expect(flags.resolve(flag).origin, FlagValueOrigin.remote);
      expect(flags.isEnabled(flag), isFalse);

      remote.values.remove('f');
      expect(flags.resolve(flag).origin, FlagValueOrigin.environment);
      expect(flags.isEnabled(flag), isTrue);

      await flags.setOverride(flag, false);
      expect(flags.resolve(flag).origin, FlagValueOrigin.override);
      expect(flags.isEnabled(flag), isFalse);
      expect(flags.hasOverride(flag), isTrue);

      await flags.clearOverride(flag);
      expect(flags.resolve(flag).origin, FlagValueOrigin.environment);
      await flags.dispose();
    },
  );

  test('a value of the wrong type is ignored by that layer', () {
    final flags = FeatureFlags(
      registry: const [size],
      environment: const StaticFeatureFlagSource({'size': 'twenty'}),
    );
    expect(flags.valueOf(size), 10);
    expect(flags.resolve(size).origin, FlagValueOrigin.flagDefault);
  });

  test('load loads every layer and emits a change', () async {
    final remote = _FakeRemote({});
    final flags = FeatureFlags(registry: const [flag], remote: remote);
    final changed = expectLater(flags.changes, emits(anything));
    await flags.load();
    await changed;
    expect(remote.loads, 1);
    await flags.dispose();
  });

  test('changes from any layer are forwarded', () async {
    final remote = _FakeRemote({});
    final flags = FeatureFlags(registry: const [flag], remote: remote);
    final forwarded = expectLater(flags.changes, emits(anything));
    remote.controller.add(null);
    await forwarded;
    await flags.dispose();
  });

  test('setOverride without an override layer is a programming error', () {
    final flags = FeatureFlags(registry: const [flag]);
    expect(flags.supportsOverrides, isFalse);
    expect(() => flags.setOverride(flag, true), throwsStateError);
  });

  test('snapshot lists every registered flag', () {
    final flags = FeatureFlags(registry: FinoraFlags.all);
    final snapshot = flags.snapshot();
    expect(snapshot.map((r) => r.flag), FinoraFlags.all);
    expect(
      snapshot.every((r) => r.origin == FlagValueOrigin.flagDefault),
      isTrue,
    );
  });

  test('registry keys are unique', () {
    final keys = FinoraFlags.all.map((f) => f.key).toSet();
    expect(keys.length, FinoraFlags.all.length);
  });
}
