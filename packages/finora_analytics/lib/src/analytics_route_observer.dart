import 'package:finora_analytics/src/analytics_event.dart';
import 'package:finora_analytics/src/analytics_tracker.dart';
import 'package:flutter/widgets.dart';

/// Emits a [ScreenViewEvent] whenever a named route becomes visible. Routes
/// without a name are ignored rather than reported as "null".
final class AnalyticsRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  AnalyticsRouteObserver(this._tracker);

  final AnalyticsTracker _tracker;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _report(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) _report(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) _report(previousRoute);
  }

  void _report(Route<dynamic> route) {
    final name = route.settings.name;
    if (name == null || name.isEmpty) return;
    _tracker.track(ScreenViewEvent(name));
  }
}
