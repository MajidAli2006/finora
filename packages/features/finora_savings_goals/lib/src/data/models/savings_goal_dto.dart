import 'package:finora_core/finora_core.dart';
import 'package:finora_savings_goals/src/domain/entities/goal_icon.dart';
import 'package:finora_savings_goals/src/domain/entities/new_savings_goal.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';

/// Wire/storage representation. The fixture form carries relative day
/// offsets (`createdDaysAgo`, `deadlineDaysAhead`) so demo goals always
/// have live deadlines.
final class SavingsGoalDto {
  const SavingsGoalDto({
    required this.id,
    required this.name,
    required this.icon,
    required this.targetMinor,
    required this.savedMinor,
    required this.currency,
    required this.createdAt,
    required this.colorIndex,
    this.deadline,
  });

  factory SavingsGoalDto.fromJson(Map<String, Object?> json) => SavingsGoalDto(
    id: json['id']! as String,
    name: json['name']! as String,
    icon: json['icon']! as String,
    targetMinor: (json['targetMinor']! as num).toInt(),
    savedMinor: (json['savedMinor']! as num).toInt(),
    currency: json['currency']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    colorIndex: (json['colorIndex']! as num).toInt(),
    deadline: switch (json['deadline']) {
      final String iso => DateTime.parse(iso),
      _ => null,
    },
  );

  factory SavingsGoalDto.fromFixture(
    Map<String, Object?> json, {
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final createdDaysAgo = (json['createdDaysAgo']! as num).toInt();
    final deadlineDaysAhead = (json['deadlineDaysAhead'] as num?)?.toInt();
    return SavingsGoalDto(
      id: json['id']! as String,
      name: json['name']! as String,
      icon: json['icon']! as String,
      targetMinor: (json['targetMinor']! as num).toInt(),
      savedMinor: (json['savedMinor']! as num).toInt(),
      currency: json['currency']! as String,
      createdAt: DateTime(today.year, today.month, today.day - createdDaysAgo),
      colorIndex: (json['colorIndex']! as num).toInt(),
      deadline: deadlineDaysAhead == null
          ? null
          : DateTime(today.year, today.month, today.day + deadlineDaysAhead),
    );
  }

  factory SavingsGoalDto.fromEntity(SavingsGoal goal) => SavingsGoalDto(
    id: goal.id,
    name: goal.name,
    icon: goal.icon.key,
    targetMinor: goal.target.minorUnits,
    savedMinor: goal.saved.minorUnits,
    currency: goal.currency.code,
    createdAt: goal.createdAt,
    colorIndex: goal.colorIndex,
    deadline: goal.deadline,
  );

  factory SavingsGoalDto.fromNew(
    NewSavingsGoal goal, {
    required String id,
    required DateTime createdAt,
  }) => SavingsGoalDto(
    id: id,
    name: goal.name,
    icon: goal.icon.key,
    targetMinor: goal.target.minorUnits,
    savedMinor: 0,
    currency: goal.target.currency.code,
    createdAt: createdAt,
    colorIndex: goal.colorIndex,
    deadline: goal.deadline,
  );

  final String id;
  final String name;
  final String icon;
  final int targetMinor;
  final int savedMinor;
  final String currency;
  final DateTime createdAt;
  final int colorIndex;
  final DateTime? deadline;

  SavingsGoalDto withSaved(int minor) => SavingsGoalDto(
    id: id,
    name: name,
    icon: icon,
    targetMinor: targetMinor,
    savedMinor: minor,
    currency: currency,
    createdAt: createdAt,
    colorIndex: colorIndex,
    deadline: deadline,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'targetMinor': targetMinor,
    'savedMinor': savedMinor,
    'currency': currency,
    'createdAt': createdAt.toIso8601String(),
    'colorIndex': colorIndex,
    'deadline': deadline?.toIso8601String(),
  };

  SavingsGoal toEntity() {
    final resolved = Currency.parse(currency);
    return SavingsGoal(
      id: id,
      name: name,
      icon: GoalIcon.fromKey(icon),
      target: Money(minorUnits: targetMinor, currency: resolved),
      saved: Money(minorUnits: savedMinor, currency: resolved),
      createdAt: createdAt,
      colorIndex: colorIndex,
      deadline: deadline,
    );
  }
}
