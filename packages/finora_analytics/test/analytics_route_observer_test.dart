import 'dart:async';

import 'package:finora_analytics/finora_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reports named routes on push and pop, ignores unnamed ones', (
    tester,
  ) async {
    final recording = RecordingAnalyticsTracker();
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        navigatorObservers: [AnalyticsRouteObserver(recording)],
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SizedBox(),
        ),
      ),
    );
    // push futures complete on pop, so they are intentionally not awaited.
    unawaited(navigatorKey.currentState!.pushNamed('/accounts'));
    await tester.pumpAndSettle();
    unawaited(
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox()),
      ),
    );
    await tester.pumpAndSettle();
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    final screens = recording.events
        .map((e) => e.parameters['screen_name'])
        .toList();
    expect(screens, ['/', '/accounts', '/accounts']);
  });
}
