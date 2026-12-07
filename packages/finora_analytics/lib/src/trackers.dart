import 'package:finora_analytics/src/analytics_event.dart';
import 'package:finora_analytics/src/analytics_tracker.dart';
import 'package:finora_core/finora_core.dart';

final class NoOpAnalyticsTracker implements AnalyticsTracker {
  const NoOpAnalyticsTracker();

  @override
  void track(AnalyticsEvent event) {}

  @override
  void setUserId(String? userId) {}

  @override
  void setUserProperty(String name, String? value) {}
}

/// Writes events to the app [Logger]; the development default.
final class LoggingAnalyticsTracker implements AnalyticsTracker {
  const LoggingAnalyticsTracker(this._logger);

  static const _tag = 'analytics';

  final Logger _logger;

  @override
  void track(AnalyticsEvent event) =>
      _logger.debug('${event.name} ${event.parameters}', tag: _tag);

  @override
  void setUserId(String? userId) =>
      _logger.debug('user=${userId ?? '(none)'}', tag: _tag);

  @override
  void setUserProperty(String name, String? value) =>
      _logger.debug('property $name=${value ?? '(cleared)'}', tag: _tag);
}

/// Fans out to several trackers, isolating each from the others' failures.
final class CompositeAnalyticsTracker implements AnalyticsTracker {
  const CompositeAnalyticsTracker(this._trackers);

  final List<AnalyticsTracker> _trackers;

  @override
  void track(AnalyticsEvent event) =>
      _forEach((tracker) => tracker.track(event));

  @override
  void setUserId(String? userId) =>
      _forEach((tracker) => tracker.setUserId(userId));

  @override
  void setUserProperty(String name, String? value) =>
      _forEach((tracker) => tracker.setUserProperty(name, value));

  void _forEach(void Function(AnalyticsTracker tracker) action) {
    for (final tracker in _trackers) {
      try {
        action(tracker);
      } on Object {
        // A misbehaving backend must not take the others down with it, and
        // analytics failures are never surfaced to the user.
      }
    }
  }
}

/// Records events in memory for tests and for the developer tools screen.
final class RecordingAnalyticsTracker implements AnalyticsTracker {
  final List<AnalyticsEvent> events = [];
  String? userId;
  final Map<String, String?> userProperties = {};

  @override
  void track(AnalyticsEvent event) => events.add(event);

  @override
  void setUserId(String? userId) => this.userId = userId;

  @override
  void setUserProperty(String name, String? value) =>
      userProperties[name] = value;
}
