import 'dart:async';

import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/l10n/generated/spending_insights_localizations.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_period.dart';
import 'package:finora_spending_insights/src/domain/services/spending_forecaster.dart';
import 'package:finora_spending_insights/src/presentation/bloc/spending_insights_cubit.dart';
import 'package:finora_spending_insights/src/presentation/bloc/spending_insights_state.dart';
import 'package:finora_spending_insights/src/presentation/navigation/spending_insights_navigation.dart';
import 'package:finora_spending_insights/src/presentation/widgets/category_breakdown.dart';
import 'package:finora_spending_insights/src/presentation/widgets/daily_spend_chart.dart';
import 'package:finora_spending_insights/src/presentation/widgets/forecast_card.dart';
import 'package:finora_spending_insights/src/presentation/widgets/period_selector.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_overview.dart';
import 'package:finora_spending_insights/src/presentation/widgets/top_merchants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Spending analysis for a chosen period.
///
/// [showForecast] is decided by the app from its feature flags; the page
/// itself knows nothing about flag infrastructure.
final class SpendingInsightsPage extends StatelessWidget {
  const SpendingInsightsPage({
    required this.createCubit,
    required this.navigation,
    required this.clock,
    super.key,
    this.showForecast = false,
  });

  final SpendingInsightsCubit Function(BuildContext context) createCubit;
  final SpendingInsightsNavigation navigation;
  final Clock clock;
  final bool showForecast;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _InsightsView(
      navigation: navigation,
      clock: clock,
      showForecast: showForecast,
    ),
  );
}

class _InsightsView extends StatelessWidget {
  const _InsightsView({
    required this.navigation,
    required this.clock,
    required this.showForecast,
  });

  final SpendingInsightsNavigation navigation;
  final Clock clock;
  final bool showForecast;

  Future<void> _refresh(BuildContext context) =>
      context.read<SpendingInsightsCubit>().refresh();

  @override
  Widget build(BuildContext context) {
    final l10n = SpendingInsightsLocalizations.of(context);
    final cubit = context.read<SpendingInsightsCubit>();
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FinoraPageHeader(title: l10n.title),
                      BlocSelector<
                        SpendingInsightsCubit,
                        SpendingInsightsState,
                        SpendingPeriod
                      >(
                        selector: (s) => s.period,
                        builder: (context, period) => PeriodSelector(
                          selected: period,
                          onChanged: (p) => unawaited(cubit.changePeriod(p)),
                        ),
                      ),
                      const SizedBox(height: FinoraSpacing.lg),
                    ],
                  ),
                ),
              ),
              BlocBuilder<SpendingInsightsCubit, SpendingInsightsState>(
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
    SpendingInsightsState state,
    SpendingInsightsLocalizations l10n,
  ) {
    final cubit = context.read<SpendingInsightsCubit>();
    final summary = state.summary;
    switch (state.status) {
      case SpendingInsightsStatus.initial:
      case SpendingInsightsStatus.loading:
        return const SliverToBoxAdapter(
          child: ContentWidth(child: _InsightsSkeleton()),
        );
      case SpendingInsightsStatus.failure:
        return SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorState(message: l10n.loadError, onRetry: cubit.load),
        );
      case SpendingInsightsStatus.success:
        if (summary == null || summary.totalSpent.isZero) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.donut_large_outlined,
              title: l10n.emptyTitle,
              message: l10n.emptyMessage,
            ),
          );
        }
        final forecast = showForecast && state.period.isOpen
            ? ForecastCard(
                key: const ValueKey('forecast'),
                forecast: SpendingForecaster.forecastMonthEnd(
                  summary,
                  now: clock.now(),
                ),
              )
            : null;
        return SliverToBoxAdapter(
          child: ContentWidth(
            child: StaggeredColumn(
              key: ValueKey(state.period),
              spacing: FinoraSpacing.lg,
              children: [
                SpendingOverview(
                  key: const ValueKey('overview'),
                  summary: summary,
                  spentChange: state.spentChange,
                ),
                ?forecast,
                CategoryBreakdown(
                  key: const ValueKey('categories'),
                  summary: summary,
                  selectedIndex: state.selectedCategory,
                  onSelected: cubit.selectCategory,
                  onOpenCategory: (category) =>
                      navigation.openCategoryTransactions(
                        category,
                        summary.range,
                      ),
                ),
                DailySpendChart(
                  key: const ValueKey('daily'),
                  summary: summary,
                ),
                if (summary.topMerchants.isNotEmpty)
                  TopMerchants(
                    key: const ValueKey('merchants'),
                    merchants: summary.topMerchants,
                  ),
              ],
            ),
          ),
        );
    }
  }
}

class _InsightsSkeleton extends StatelessWidget {
  const _InsightsSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.lg,
      children: [
        Row(
          spacing: FinoraSpacing.md,
          children: [
            Expanded(child: FinoraSkeleton(height: 96, radius: FinoraRadii.lg)),
            Expanded(child: FinoraSkeleton(height: 96, radius: FinoraRadii.lg)),
          ],
        ),
        FinoraSkeleton(height: 280, radius: FinoraRadii.lg),
        FinoraSkeleton(height: 200, radius: FinoraRadii.lg),
      ],
    ),
  );
}
