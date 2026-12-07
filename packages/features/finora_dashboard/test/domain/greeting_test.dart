import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('greeting period follows the hour, with late nights as evening', () {
    expect(Greeting.periodFor(DateTime(2026, 1, 1, 3)), GreetingPeriod.evening);
    expect(Greeting.periodFor(DateTime(2026, 1, 1, 5)), GreetingPeriod.morning);
    expect(
      Greeting.periodFor(DateTime(2026, 1, 1, 11, 59)),
      GreetingPeriod.morning,
    );
    expect(
      Greeting.periodFor(DateTime(2026, 1, 1, 12)),
      GreetingPeriod.afternoon,
    );
    expect(
      Greeting.periodFor(DateTime(2026, 1, 1, 18)),
      GreetingPeriod.evening,
    );
  });

  test('first name takes the first word and tolerates padding', () {
    expect(Greeting.firstName('  Alex   Morgan '), 'Alex');
    expect(Greeting.firstName(''), '');
  });
}
