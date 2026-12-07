import 'dart:async';

import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/l10n/generated/dashboard_localizations.dart';
import 'package:finora_dashboard/src/domain/entities/dashboard_section.dart';
import 'package:finora_dashboard/src/domain/services/greeting.dart';
import 'package:finora_dashboard/src/presentation/bloc/dashboard_cubit.dart';
import 'package:finora_dashboard/src/presentation/bloc/dashboard_state.dart';
import 'package:finora_dashboard/src/presentation/navigation/dashboard_navigation.dart';
import 'package:finora_dashboard/src/presentation/widgets/dashboard_section_card.dart';
import 'package:finora_dashboard/src/presentation/widgets/quick_actions.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The home overview. [displayName] and [unreadNotifications] come from the
/// app, which owns the session and the shared notifications state.
final class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.createCubit,
    required this.navigation,
    required this.clock,
    required this.displayName,
    super.key,
    this.unreadNotifications = 0,
  });

  final DashboardCubit Function(BuildContext context) createCubit;
  final DashboardNavigation navigation;
  final Clock clock;
  final String displayName;
  final int unreadNotifications;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _DashboardView(
      navigation: navigation,
      clock: clock,
      displayName: displayName,
      unreadNotifications: unreadNotifications,
    ),
  );
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({
    required this.navigation,
    required this.clock,
    required this.displayName,
    required this.unreadNotifications,
  });

  final DashboardNavigation navigation;
  final Clock clock;
  final String displayName;
  final int unreadNotifications;

  Future<void> _refresh(BuildContext context) =>
      context.read<DashboardCubit>().refresh();

  String _greeting(DashboardLocalizations l10n) {
    final name = Greeting.firstName(displayName);
    return switch (Greeting.periodFor(clock.now())) {
      GreetingPeriod.morning => l10n.greetingMorning(name),
      GreetingPeriod.afternoon => l10n.greetingAfternoon(name),
      GreetingPeriod.evening => l10n.greetingEvening(name),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DashboardLocalizations.of(context);
    return Scaffold(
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
                    title: _greeting(l10n),
                    subtitle: l10n.overviewSubtitle,
                    actions: [
                      FinoraIconButton(
                        icon: Icons.notifications_outlined,
                        semanticLabel: l10n.unreadNotifications(
                          unreadNotifications,
                        ),
                        badge: unreadNotifications > 0,
                        onPressed: navigation.openNotifications,
                      ),
                      FinoraIconButton(
                        icon: Icons.settings_outlined,
                        semanticLabel: l10n.settings,
                        onPressed: navigation.openSettings,
                      ),
                    ],
                  ),
                ),
              ),
              BlocBuilder<DashboardCubit, DashboardState>(
                builder: (context, state) => _body(context, state, l10n),
              ),
              const SliverBottomSpacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    DashboardState state,
    DashboardLocalizations l10n,
  ) {
    final cubit = context.read<DashboardCubit>();
    switch (state.status) {
      case DashboardStatus.initial:
      case DashboardStatus.loading:
        return const SliverToBoxAdapter(
          child: ContentWidth(child: _DashboardSkeleton()),
        );
      case DashboardStatus.failure:
        return SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(message: l10n.loadError, onRetry: cubit.load),
        );
      case DashboardStatus.success:
        final summary = state.summary;
        return SliverToBoxAdapter(
          child: ContentWidth(
            child: StaggeredColumn(
              spacing: FinoraSpacing.xl,
              children: [
                if (summary != null)
                  NetWorthCard(
                    key: const ValueKey('net-worth'),
                    summary: summary,
                    hidden: state.balancesHidden,
                    onToggleHidden: () =>
                        unawaited(cubit.toggleBalancesHidden()),
                  ),
                QuickActions(
                  key: const ValueKey('quick-actions'),
                  onInsights: navigation.openInsights,
                  onTransactions: navigation.openTransactions,
                  onGoals: navigation.openGoals,
                ),
                DashboardSectionCard(
                  key: const ValueKey('accounts'),
                  title: l10n.accounts,
                  onSeeAll: navigation.openAccounts,
                  failed: state.failed(DashboardSection.accounts),
                  retrying: state.isRetrying(DashboardSection.accounts),
                  onRetry: () =>
                      unawaited(cubit.retry(DashboardSection.accounts)),
                  isEmpty: state.accounts.isEmpty,
                  emptyMessage: l10n.noAccounts,
                  child: _AccountCarousel(
                    accounts: state.accounts,
                    hidden: state.balancesHidden,
                    onTap: navigation.openAccount,
                  ),
                ),
                DashboardSectionCard(
                  key: const ValueKey('activity'),
                  title: l10n.recentActivity,
                  onSeeAll: navigation.openTransactions,
                  failed: state.failed(DashboardSection.activity),
                  retrying: state.isRetrying(DashboardSection.activity),
                  onRetry: () =>
                      unawaited(cubit.retry(DashboardSection.activity)),
                  isEmpty: state.recent.isEmpty,
                  emptyMessage: l10n.noActivity,
                  child: FinoraCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: FinoraSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        for (final transaction in state.recent)
                          TransactionTile(
                            transaction: transaction,
                            dateRelativeTo: clock.now(),
                            onTap: () =>
                                navigation.openTransaction(transaction),
                          ),
                      ],
                    ),
                  ),
                ),
                DashboardSectionCard(
                  key: const ValueKey('goals'),
                  title: l10n.goals,
                  onSeeAll: navigation.openGoals,
                  failed: state.failed(DashboardSection.goals),
                  retrying: state.isRetrying(DashboardSection.goals),
                  onRetry: () => unawaited(cubit.retry(DashboardSection.goals)),
                  isEmpty: state.goals.isEmpty,
                  emptyMessage: l10n.noGoals,
                  child: Column(
                    spacing: FinoraSpacing.md,
                    children: [
                      for (final goal in state.goals)
                        GoalCard(
                          goal: goal,
                          now: clock.now(),
                          onTap: () => navigation.openGoal(goal),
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
}

/// Horizontally scrolling account cards with snap-to-card physics.
/// Horizontal strip of account tiles. The strip is as tall as its tallest
/// tile and tiles widen with the text size, so long names and large
/// accessibility text wrap instead of clipping.
class _AccountCarousel extends StatelessWidget {
  const _AccountCarousel({
    required this.accounts,
    required this.hidden,
    required this.onTap,
  });

  static const _tileWidth = 236.0;

  final List<Account> accounts;
  final bool hidden;
  final ValueChanged<Account> onTap;

  @override
  Widget build(BuildContext context) {
    final width = FinoraTextScale.of(context).scale(_tileWidth, max: 1.5);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      physics: const BouncingScrollPhysics(),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: FinoraSpacing.md,
          children: [
            for (final account in accounts)
              SizedBox(
                width: width,
                child: AccountCard(
                  account: account,
                  hidden: hidden,
                  layout: AccountCardLayout.tile,
                  onTap: () => onTap(account),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.xl,
      children: [
        FinoraSkeleton(height: 168, radius: FinoraRadii.lg),
        Row(
          spacing: FinoraSpacing.md,
          children: [
            Expanded(child: FinoraSkeleton(height: 84, radius: FinoraRadii.lg)),
            Expanded(child: FinoraSkeleton(height: 84, radius: FinoraRadii.lg)),
            Expanded(child: FinoraSkeleton(height: 84, radius: FinoraRadii.lg)),
          ],
        ),
        FinoraSkeleton(height: 150, radius: FinoraRadii.lg),
        FinoraSkeleton(height: 220, radius: FinoraRadii.lg),
      ],
    ),
  );
}
