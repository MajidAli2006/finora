import 'package:finora_analytics/finora_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts snake_case names with primitive parameters', () {
    final event = AnalyticsEvent(
      'goal_created',
      parameters: const {'amount': 100, 'recurring': true},
    );
    expect(event.name, 'goal_created');
    expect(event.parameters['amount'], 100);
  });

  test('rejects names that are not snake_case', () {
    expect(() => AnalyticsEvent('GoalCreated'), throwsA(isA<AssertionError>()));
    expect(
      () => AnalyticsEvent('goal-created'),
      throwsA(isA<AssertionError>()),
    );
  });

  test('rejects non-primitive parameters', () {
    expect(
      () => AnalyticsEvent('x', parameters: const {'list': <Object>[]}),
      throwsA(isA<AssertionError>()),
    );
  });

  test('ScreenViewEvent carries the screen name', () {
    final event = ScreenViewEvent('dashboard');
    expect(event.name, 'screen_view');
    expect(event.parameters, {'screen_name': 'dashboard'});
  });

  test('events are value-equal', () {
    expect(
      AnalyticsEvent('a', parameters: const {'k': 1}),
      AnalyticsEvent('a', parameters: const {'k': 1}),
    );
  });
}
