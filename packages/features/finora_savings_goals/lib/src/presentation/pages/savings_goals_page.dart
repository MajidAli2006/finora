import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/l10n/generated/savings_goals_localizations.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_cubit.dart';
import 'package:finora_savings_goals/src/presentation/bloc/savings_goals_state.dart';
import 'package:finora_savings_goals/src/presentation/navigation/savings_goals_navigation.dart';
import 'package:finora_savings_goals/src/presentation/sheets/goal_form_sheet.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_card.dart';
import 'package:finora_savings_goals/src/presentation/widgets/goal_formatting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Every goal with an overall progress summary and a way to add one.
final class SavingsGoalsPage extends StatelessWidget {
  const SavingsGoalsPage({
    required this.createCubit,
    required this.navigation,
    required this.clock,
    super.key,
  });

  final SavingsGoalsCubit Function(BuildContext context) createCubit;
  final SavingsGoalsNavigation navigation;
  final Clock clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _GoalsView(navigation: navigation, clock: clock),
  );
}

class _GoalsView extends StatelessWidget {
  const _GoalsView({required this.navigation, required this.clock});

  final SavingsGoalsNavigation navigation;
  final Clock clock;

  Future<void> _refresh(BuildContext context) =>
      context.read<SavingsGoalsCubit>().refresh();

  void _openForm(BuildContext context) => unawaited(
    GoalFormSheet.show(
      context,
      cubit: context.read<SavingsGoalsCubit>(),
      clock: clock,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = SavingsGoalsLocalizations.of(context);
    final compact =
        FinoraLayout.of(context).sizeClass == WindowSizeClass.compact;
    return Scaffold(
      floatingActionButtonLocation: FloatingDock.floatingActionButtonLocation(
        context,
      ),
      floatingActionButton: compact
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newGoal),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: () => _refresh(context),
          edgeOffset: 80,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ContentWidth(
                  child: FinoraPageHeader(
                    title: l10n.title,
                    actions: [
                      if (!compact)
                        FinoraButton(
                          label: l10n.newGoal,
                          icon: Icons.add_rounded,
                          size: FinoraButtonSize.small,
                          onPressed: () => _openForm(context),
                        ),
                    ],
                  ),
                ),
              ),
              BlocBuilder<SavingsGoalsCubit, SavingsGoalsState>(
                builder: (context, state) => switch (state.status) {
                  SavingsGoalsStatus.initial ||
                  SavingsGoalsStatus.loading => const SliverToBoxAdapter(
                    child: ContentWidth(child: _GoalsSkeleton()),
                  ),
                  SavingsGoalsStatus.failure => SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: l10n.loadError,
                      onRetry: context.read<SavingsGoalsCubit>().load,
                    ),
                  ),
                  SavingsGoalsStatus.success when state.goals.isEmpty =>
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.savings_outlined,
                        title: l10n.emptyTitle,
                        message: l10n.emptyMessage,
                        actionLabel: l10n.newGoal,
                        onAction: () => _openForm(context),
                      ),
                    ),
                  SavingsGoalsStatus.success => SliverToBoxAdapter(
                    child: ContentWidth(
                      child: _Loaded(
                        state: state,
                        navigation: navigation,
                        now: clock.now(),
                      ),
                    ),
                  ),
                },
              ),
              const SliverBottomSpacer(extra: FinoraSpacing.huge * 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.state,
    required this.navigation,
    required this.now,
  });

  final SavingsGoalsState state;
  final SavingsGoalsNavigation navigation;
  final DateTime now;

  @override
  Widget build(BuildContext context) => StaggeredColumn(
    spacing: FinoraSpacing.lg,
    children: [
      if (state.totalSaved case final saved?)
        _SummaryCard(
          key: const ValueKey('summary'),
          saved: saved,
          target: state.totalTarget!,
          progress: state.overallProgress,
        ),
      // Cards flow into as many columns as fit and keep their natural
      // height, so wrapped names never clip.
      LayoutBuilder(
        key: const ValueKey('grid'),
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 420).floor().clamp(1, 3);
          final width =
              (constraints.maxWidth - FinoraSpacing.md * (columns - 1)) /
              columns;
          return Wrap(
            spacing: FinoraSpacing.md,
            runSpacing: FinoraSpacing.md,
            children: [
              for (final (index, goal) in state.goals.indexed)
                SizedBox(
                  width: width,
                  child: FadeSlideIn(
                    key: ValueKey(goal.id),
                    delay: FinoraMotion.stagger * index.clamp(0, 8),
                    child: GoalCard(
                      goal: goal,
                      now: now,
                      onTap: () => navigation.openGoal(goal),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.saved,
    required this.target,
    required this.progress,
    super.key,
  });

  final Money saved;
  final Money target;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = GoalFormatting.of(context);
    final l10n = format.l10n;
    return FinoraCard(
      style: FinoraCardStyle.filled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FinoraSpacing.sm,
        children: [
          Text(
            l10n.totalSaved,
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: FinoraSpacing.sm,
            children: [
              AnimatedCount(
                value: saved.minorUnits,
                builder: (context, value) => Text(
                  format.money.format(
                    Money(minorUnits: value, currency: saved.currency),
                  ),
                  style: FinoraTypography.numeric(
                    context.textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  semanticsLabel: format.money.format(saved),
                ),
              ),
              Text(
                l10n.ofTarget(format.money.format(target)),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          Semantics(
            label: context.dsL10n.percentOfTotal(
              (progress * 100).round().toString(),
            ),
            child: ClipRRect(
              borderRadius: FinoraRadii.chip,
              child: SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    ColoredBox(
                      color: colors.surfaceMuted,
                      child: const SizedBox.expand(),
                    ),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: progress),
                      duration: MotionPreferences.resolve(
                        context,
                        FinoraMotion.emphasis,
                      ),
                      curve: FinoraMotion.emphasised,
                      builder: (context, value, _) => FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: value.clamp(0, 1),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: colors.brandGradient,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalsSkeleton extends StatelessWidget {
  const _GoalsSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.md,
      children: [
        const FinoraSkeleton(height: 120, radius: FinoraRadii.lg),
        for (var i = 0; i < 3; i++)
          const FinoraSkeleton(height: 132, radius: FinoraRadii.lg),
      ],
    ),
  );
}
