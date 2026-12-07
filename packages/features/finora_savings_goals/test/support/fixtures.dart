import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';

final clock = FixedClock(DateTime(2026, 6, 15, 12));

Money gbp(int minor) => Money(minorUnits: minor, currency: Currency.gbp);

SavingsGoal goal({
  String id = 'goal-japan',
  String name = 'Trip to Japan',
  GoalIcon icon = GoalIcon.flight,
  int targetMinor = 450000,
  int savedMinor = 287500,
  int createdDaysAgo = 95,
  int? deadlineDaysAhead = 140,
  int colorIndex = 0,
}) {
  final today = DateTime(2026, 6, 15);
  return SavingsGoal(
    id: id,
    name: name,
    icon: icon,
    target: gbp(targetMinor),
    saved: gbp(savedMinor),
    createdAt: today.subtract(Duration(days: createdDaysAgo)),
    colorIndex: colorIndex,
    deadline: deadlineDaysAhead == null
        ? null
        : today.add(Duration(days: deadlineDaysAhead)),
  );
}

Map<String, Object?> fixtureRow({
  required String id,
  String name = 'Trip to Japan',
  String icon = 'flight',
  int targetMinor = 450000,
  int savedMinor = 287500,
  int? deadlineDaysAhead = 140,
  int createdDaysAgo = 95,
  int colorIndex = 0,
}) => {
  'id': id,
  'name': name,
  'icon': icon,
  'targetMinor': targetMinor,
  'savedMinor': savedMinor,
  'currency': 'GBP',
  'deadlineDaysAhead': deadlineDaysAhead,
  'createdDaysAgo': createdDaysAgo,
  'colorIndex': colorIndex,
};
