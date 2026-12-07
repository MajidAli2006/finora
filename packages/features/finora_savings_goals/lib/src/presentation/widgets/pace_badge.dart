import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/services/contribution_planner.dart';
import 'package:flutter/material.dart';

/// Shows whether a goal is ahead, on track or behind its deadline.
final class PaceBadge extends StatelessWidget {
  const PaceBadge({required this.pace, super.key});

  final GoalPace pace;

  @override
  Widget build(BuildContext context) {
    final l10n = SavingsGoalsLocalizations.of(context);
    return switch (pace) {
      GoalPace.funded => FinoraBadge(
        label: l10n.funded,
        tone: FinoraBadgeTone.success,
        icon: Icons.check_circle_rounded,
      ),
      GoalPace.ahead => FinoraBadge(
        label: l10n.ahead,
        tone: FinoraBadgeTone.success,
        icon: Icons.trending_up_rounded,
      ),
      GoalPace.onTrack => FinoraBadge(
        label: l10n.onTrack,
        tone: FinoraBadgeTone.info,
        icon: Icons.schedule_rounded,
      ),
      GoalPace.behind => FinoraBadge(
        label: l10n.behind,
        tone: FinoraBadgeTone.warning,
        icon: Icons.trending_down_rounded,
      ),
      GoalPace.noDeadline => FinoraBadge(
        label: l10n.noDeadline,
        icon: Icons.all_inclusive_rounded,
      ),
    };
  }
}
