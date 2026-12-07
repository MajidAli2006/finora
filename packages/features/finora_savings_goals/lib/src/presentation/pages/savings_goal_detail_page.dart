import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/domain/entities/savings_goal.dart';
import 'package:finora_savings_goals/src/domain/services/contribution_planner.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_cubit.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_state.dart';
import 'package:finora_savings_goals/src/presentation/navigation/savings_goals_navigation.dart';
import 'package:finora_savings_goals/src/presentation/sheets/contribute_sheet.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_card.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_formatting.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_icon_presentation.dart';
import 'package:finora_savings_goals/src/presentation/widgets/pace_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One goal: large progress ring, pacing, the optional monthly suggestion,
/// and actions to add money or delete.
///
/// [showSuggestions] is decided by the app from its feature flags so this
/// package stays independent of the flag infrastructure.
final class SavingsGoalDetailPage extends StatelessWidget {
  const SavingsGoalDetailPage({
    required this.goalId,
    required this.createCubit,
    required this.navigation,
    required this.clock,
    required this.showSuggestions,
    super.key,
    this.initial,
  });

  final String goalId;
  final SavingsGoalsCubit Function(BuildContext context) createCubit;
  final SavingsGoalsNavigation navigation;
  final Clock clock;
  final bool showSuggestions;

  /// The goal as the list knew it, so the page renders without waiting.
  final SavingsGoal? initial;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _DetailView(
      goalId: goalId,
      initial: initial,
      navigation: navigation,
      clock: clock,
      showSuggestions: showSuggestions,
    ),
  );
}

class _DetailView extends StatelessWidget {
  const _DetailView({
    required this.goalId,
    required this.initial,
    required this.navigation,
    required this.clock,
    required this.showSuggestions,
  });

  final String goalId;
  final SavingsGoal? initial;
  final SavingsGoalsNavigation navigation;
  final Clock clock;
  final bool showSuggestions;

  Future<void> _confirmDelete(BuildContext context, SavingsGoal goal) async {
    final l10n = SavingsGoalsLocalizations.of(context);
    final cubit = context.read<SavingsGoalsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final failure = await cubit.deleteGoal(goal);
    if (!context.mounted) return;
    if (failure != null) {
      FinoraFeedback.show(context, l10n.saveFailed, tone: FeedbackTone.error);
      return;
    }
    FinoraFeedback.show(context, l10n.goalDeleted, tone: FeedbackTone.success);
    navigation.closeGoal();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = SavingsGoalsLocalizations.of(context);
    return BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
      builder: (context, state) {
        final goal = state.goalById(goalId) ?? initial;
        final body = switch ((goal, state.status)) {
          (null, SavingsGoalsStatus.failure || SavingsGoalsStatus.success) =>
            ErrorState(
              message: l10n.loadError,
              onRetry: context.read<SavingsGoalsCubit>().load,
            ),
          (null, _) => const Center(child: CircularProgressIndicator()),
          (final SavingsGoal goal, _) => _Loaded(
            goal: goal,
            now: clock.now(),
            showSuggestions: showSuggestions,
            onContribute: () => unawaited(
              ContributeSheet.show(
                context,
                goal: goal,
                cubit: context.read<SavingsGoalsCubit>(),
              ),
            ),
            onDelete: () => unawaited(_confirmDelete(context, goal)),
          ),
        };
        return Scaffold(
          appBar: AppBar(title: Text(goal?.name ?? '')),
          body: body,
        );
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.goal,
    required this.now,
    required this.showSuggestions,
    required this.onContribute,
    required this.onDelete,
  });

  final SavingsGoal goal;
  final DateTime now;
  final bool showSuggestions;
  final VoidCallback onContribute;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = GoalFormatting.of(context);
    final l10n = format.l10n;
    final tint = goal.isFunded
        ? colors.income
        : colors.chartColor(goal.colorIndex);
    final suggestion = showSuggestions
        ? ContributionPlanner.suggestMonthly(goal, now: now)
        : null;
    final monthsLeft = ContributionPlanner.monthsLeft(goal, now: now);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: FinoraSpacing.huge + MediaQuery.paddingOf(context).bottom,
      ),
      child: ContentWidth(
        child: StaggeredColumn(
          spacing: FinoraSpacing.lg,
          children: [
            const SizedBox(height: FinoraSpacing.lg),
            Column(
              key: const ValueKey('ring'),
              children: [
                Hero(
                  tag: GoalCard.heroTag(goal),
                  child: FinoraProgressRing(
                    progress: goal.progress,
                    color: tint,
                    size: 148,
                    strokeWidth: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(goal.icon.glyph, color: tint, size: 28),
                        const SizedBox(height: FinoraSpacing.xs),
                        Text(
                          format.percent(goal.progress),
                          style: FinoraTypography.numeric(
                            context.textTheme.titleLarge!.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: FinoraSpacing.lg),
                AnimatedCount(
                  value: goal.saved.minorUnits,
                  builder: (context, value) => Text(
                    format.money.format(
                      Money(minorUnits: value, currency: goal.currency),
                    ),
                    style: FinoraTypography.numeric(
                      context.textTheme.displaySmall!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    semanticsLabel: format.money.format(goal.saved),
                  ),
                ),
                const SizedBox(height: FinoraSpacing.xs),
                Text(
                  l10n.ofTarget(format.money.format(goal.target)),
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: FinoraSpacing.md),
                Wrap(
                  spacing: FinoraSpacing.sm,
                  runSpacing: FinoraSpacing.xs,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PaceBadge(pace: ContributionPlanner.pace(goal, now: now)),
                    if (goal.deadline case final deadline? when !goal.isFunded)
                      Text(
                        '${l10n.dueOn(format.date(deadline))}'
                        '${monthsLeft == null ? '' : ' · '
                                  '${l10n.monthsLeft(monthsLeft)}'}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (suggestion case final amount?)
              FinoraCard(
                key: const ValueKey('suggestion'),
                style: FinoraCardStyle.filled,
                child: Row(
                  spacing: FinoraSpacing.md,
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: colors.accent),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: FinoraSpacing.xxs,
                        children: [
                          Text(
                            l10n.suggestionTitle,
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            l10n.suggestionBody(
                              format.money.format(amount),
                              format.date(goal.deadline!),
                            ),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (!goal.isFunded)
              FinoraButton(
                key: const ValueKey('add-money'),
                label: l10n.addMoney,
                icon: Icons.add_rounded,
                expand: true,
                onPressed: onContribute,
              ),
            FinoraButton(
              key: const ValueKey('delete'),
              label: l10n.delete,
              icon: Icons.delete_outline_rounded,
              variant: FinoraButtonVariant.ghost,
              expand: true,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
