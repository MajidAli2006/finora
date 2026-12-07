import 'package:finora_feature_flags/src/feature_flag.dart';

/// A layer that may know a flag's value. Returning `null` means "no
/// opinion", letting the next layer answer.
abstract interface class FeatureFlagSource {
  /// Fetch or prepare values. Must never throw: a flag source that is down
  /// should simply have no opinion.
  Future<void> load();

  T? valueOf<T extends Object>(FeatureFlag<T> flag);

  /// Emits when values may have changed (remote update, override edited).
  Stream<void> get changes;
}
