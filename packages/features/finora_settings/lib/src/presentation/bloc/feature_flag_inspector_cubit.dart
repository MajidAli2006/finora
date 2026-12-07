import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class FeatureFlagInspectorState extends Equatable {
  const FeatureFlagInspectorState({
    this.flags = const [],
    this.supportsOverrides = false,
  });

  final List<ResolvedFlag> flags;
  final bool supportsOverrides;

  bool get hasOverrides =>
      flags.any((flag) => flag.origin == FlagValueOrigin.override);

  @override
  List<Object?> get props => [flags, supportsOverrides];
}

/// Mirrors [FeatureFlags] for the developer inspector and writes overrides
/// back. Lives in the settings feature because that is where the screen is;
/// nothing else in the app should mutate flags.
final class FeatureFlagInspectorCubit extends Cubit<FeatureFlagInspectorState> {
  FeatureFlagInspectorCubit(this._flags)
    : super(
        FeatureFlagInspectorState(
          flags: _flags.snapshot(),
          supportsOverrides: _flags.supportsOverrides,
        ),
      ) {
    _subscription = _flags.changes.listen((_) => _refresh());
  }

  final FeatureFlags _flags;
  late final StreamSubscription<void> _subscription;

  void _refresh() {
    if (isClosed) return;
    emit(
      FeatureFlagInspectorState(
        flags: _flags.snapshot(),
        supportsOverrides: _flags.supportsOverrides,
      ),
    );
  }

  Future<void> setBool(FeatureFlag<Object> flag, {required bool value}) =>
      _override(flag, value);

  /// Parses [text] according to the flag's type. Returns false when the
  /// text is not a valid value, leaving the flag untouched.
  Future<bool> setFromText(FeatureFlag<Object> flag, String text) async {
    final current = _flags.valueOf(flag);
    final parsed = switch (current) {
      int() => int.tryParse(text.trim()),
      bool() => switch (text.trim().toLowerCase()) {
        'true' => true,
        'false' => false,
        _ => null,
      },
      _ => text,
    };
    if (parsed == null) return false;
    await _override(flag, parsed);
    return true;
  }

  Future<void> clear(FeatureFlag<Object> flag) async {
    await _flags.clearOverride(flag);
    _refresh();
  }

  Future<void> clearAll() async {
    await _flags.clearAllOverrides();
    _refresh();
  }

  Future<void> _override(FeatureFlag<Object> flag, Object value) async {
    await _flags.setOverride(flag, value);
    _refresh();
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
