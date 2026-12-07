import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';
import 'package:finora_savings_goals/src/domain/services/contribution_planner.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_formatting.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_icon_presentation.dart';
import 'package:finora_savings_goals/src/presentation/widgets/pace_badge.dart';
import 'package:flutter/material.dart';

/// One goal in the grid: animated progress ring, amounts and pace.
final class GoalCard extends StatelessWidget {
  const GoalCard({
    required this.goal,
    required this.now,
    super.key,
    this.onTap,
  });

  final SavingsGoal goal;
  final DateTime now;
  final VoidCallback? onTap;

  static String heroTag(SavingsGoal goal) => 'goal-ring-${goal.id}';

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = GoalFormatting.of(context);
    final l10n = format.l10n;
    final tint = goal.isFunded
        ? colors.income
        : colors.chartColor(goal.colorIndex);
    final saved = format.money.format(goal.saved);
    final target = format.money.format(goal.target);

    return Semantics(
      label: l10n.goalSemantics(
        goal.name,
        (goal.progress * 100).round(),
        saved,
        target,
      ),
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: FinoraCard(
        onTap: onTap,
        child: Row(
          spacing: FinoraSpacing.lg,
          children: [
            Hero(
              tag: heroTag(goal),
              child: FinoraProgressRing(
                progress: goal.progress,
                color: tint,
                size: 64,
                child: Icon(goal.icon.glyph, color: tint, size: 24),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FinoraSpacing.xs,
                children: [
                  Text(goal.name, style: context.textTheme.titleMedium),
                  Text(
                    l10n.savedOfTarget(saved, target),
                    style: FinoraTypography.numeric(
                      context.textTheme.bodyMedium!.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: FinoraSpacing.sm,
                    runSpacing: FinoraSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      PaceBadge(pace: ContributionPlanner.pace(goal, now: now)),
                      if (goal.deadline case final deadline?
                          when !goal.isFunded)
                        Text(
                          l10n.dueOn(format.date(deadline)),
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
