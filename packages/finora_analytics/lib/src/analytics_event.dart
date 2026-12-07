import 'package:equatable/equatable.dart';

/// A named product event with flat parameters. Names are `snake_case` and
/// parameters are primitives only, which keeps every backend (Firebase,
/// Segment, a log file) happy without per-backend mapping.
final class AnalyticsEvent extends Equatable {
  AnalyticsEvent(this.name, {this.parameters = const {}})
    : assert(
        _namePattern.hasMatch(name),
        'Event name must be snake_case: $name',
      ),
      assert(
        parameters.values.every(
          (value) => value is String || value is num || value is bool,
        ),
        'Parameters must be String, num or bool',
      );

  static final _namePattern = RegExp(r'^[a-z][a-z0-9_]{0,39}$');

  final String name;
  final Map<String, Object> parameters;

  @override
  List<Object?> get props => [name, parameters];

  @override
  String toString() => 'AnalyticsEvent($name, $parameters)';
}

/// Screen views are frequent enough to deserve a dedicated constructor.
final class ScreenViewEvent extends AnalyticsEvent {
  ScreenViewEvent(String screenName)
    : super('screen_view', parameters: {'screen_name': screenName});
}
