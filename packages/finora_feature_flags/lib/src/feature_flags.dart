import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:finora_feature_flags/src/feature_flag.dart';
import 'package:finora_feature_flags/src/feature_flag_source.dart';
import 'package:finora_feature_flags/src/sources/override_feature_flag_source.dart';

/// Where a resolved value came from, for the developer inspector.
enum FlagValueOrigin { override, remote, environment, flagDefault }

final class ResolvedFlag extends Equatable {
  const ResolvedFlag({
    required this.flag,
    required this.value,
    required this.origin,
  });

  final FeatureFlag<Object> flag;
  final Object value;
  final FlagValueOrigin origin;

  @override
  List<Object?> get props => [flag, value, origin];
}

/// Resolves flags through ordered layers and notifies listeners when any
/// layer changes. Every layer is optional except the flag's own default, so
/// the app always has an answer even when storage and network are down.
final class FeatureFlags {
  FeatureFlags({
    required List<FeatureFlag<Object>> registry,
    this._overrides,
    this._remote,
    this._environment,
  }) : _registry = List.unmodifiable(registry) {
    for (final source in _sources) {
      _subscriptions.add(source.changes.listen((_) => _changes.add(null)));
    }
  }

  final List<FeatureFlag<Object>> _registry;
  final OverrideFeatureFlagSource? _overrides;
  final FeatureFlagSource? _remote;
  final FeatureFlagSource? _environment;
  final _changes = StreamController<void>.broadcast();
  final List<StreamSubscription<void>> _subscriptions = [];

  List<FeatureFlagSource> get _sources => [
    if (_overrides != null) _overrides,
    if (_remote != null) _remote,
    if (_environment != null) _environment,
  ];

  /// Loads every layer. Failures inside a layer are that layer's problem
  /// (see [FeatureFlagSource.load]); this never throws.
  Future<void> load() async {
    await Future.wait(_sources.map((source) => source.load()));
    _changes.add(null);
  }

  Stream<void> get changes => _changes.stream;

  List<FeatureFlag<Object>> get registry => _registry;

  bool isEnabled(FeatureFlag<bool> flag) => valueOf(flag);

  T valueOf<T extends Object>(FeatureFlag<T> flag) => resolve(flag).value as T;

  ResolvedFlag resolve<T extends Object>(FeatureFlag<T> flag) {
    final override = _overrides?.valueOf(flag);
    if (override != null) {
      return ResolvedFlag(
        flag: flag,
        value: override,
        origin: FlagValueOrigin.override,
      );
    }
    final remote = _remote?.valueOf(flag);
    if (remote != null) {
      return ResolvedFlag(
        flag: flag,
        value: remote,
        origin: FlagValueOrigin.remote,
      );
    }
    final environment = _environment?.valueOf(flag);
    if (environment != null) {
      return ResolvedFlag(
        flag: flag,
        value: environment,
        origin: FlagValueOrigin.environment,
      );
    }
    return ResolvedFlag(
      flag: flag,
      value: flag.defaultValue,
      origin: FlagValueOrigin.flagDefault,
    );
  }

  /// Every registered flag with its current value and origin.
  List<ResolvedFlag> snapshot() =>
      _registry.map(resolve).toList(growable: false);

  bool get supportsOverrides => _overrides != null;

  Future<void> setOverride<T extends Object>(
    FeatureFlag<T> flag,
    T value,
  ) async {
    final overrides = _overrides;
    if (overrides == null) throw StateError('Overrides are not enabled');
    await overrides.setOverride(flag, value);
  }

  Future<void> clearOverride(FeatureFlag<Object> flag) async =>
      _overrides?.clearOverride(flag);

  Future<void> clearAllOverrides() async => _overrides?.clearAll();

  bool hasOverride(FeatureFlag<Object> flag) =>
      _overrides?.hasOverride(flag) ?? false;

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _changes.close();
  }
}
