import 'package:finora_feature_flags/src/feature_flag.dart';
import 'package:finora_feature_flags/src/feature_flag_source.dart';

/// Fixed values, used for per-environment defaults (demo enables more than
/// production) and as a test double.
final class StaticFeatureFlagSource implements FeatureFlagSource {
  const StaticFeatureFlagSource(this._values);

  final Map<String, Object> _values;

  @override
  Future<void> load() async {}

  @override
  T? valueOf<T extends Object>(FeatureFlag<T> flag) {
    final value = _values[flag.key];
    return value is T ? value : null;
  }

  @override
  Stream<void> get changes => const Stream.empty();
}
