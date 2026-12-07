import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/entities/goal_icon.dart';
import 'package:flutter/material.dart';

/// Glyph and localised label for each goal icon.
extension GoalIconPresentation on GoalIcon {
  IconData get glyph => switch (this) {
    GoalIcon.flight => Icons.flight_takeoff_rounded,
    GoalIcon.shield => Icons.shield_outlined,
    GoalIcon.bike => Icons.pedal_bike_rounded,
    GoalIcon.laptop => Icons.laptop_mac_rounded,
    GoalIcon.home => Icons.home_outlined,
    GoalIcon.car => Icons.directions_car_outlined,
    GoalIcon.gift => Icons.card_giftcard_rounded,
    GoalIcon.education => Icons.school_outlined,
    GoalIcon.other => Icons.savings_outlined,
  };

  String label(SavingsGoalsLocalizations l10n) => switch (this) {
    GoalIcon.flight => l10n.iconFlight,
    GoalIcon.shield => l10n.iconShield,
    GoalIcon.bike => l10n.iconBike,
    GoalIcon.laptop => l10n.iconLaptop,
    GoalIcon.home => l10n.iconHome,
    GoalIcon.car => l10n.iconCar,
    GoalIcon.gift => l10n.iconGift,
    GoalIcon.education => l10n.iconEducation,
    GoalIcon.other => l10n.iconOther,
  };
}
