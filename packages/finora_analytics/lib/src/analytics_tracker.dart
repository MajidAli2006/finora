import 'package:finora_analytics/src/analytics_event.dart';

/// Destination for product analytics. Implementations must never throw;
/// analytics is observability, not business logic.
abstract interface class AnalyticsTracker {
  void track(AnalyticsEvent event);

  /// Associates subsequent events with a user. Pass `null` on sign-out.
  void setUserId(String? userId);

  void setUserProperty(String name, String? value);
}
