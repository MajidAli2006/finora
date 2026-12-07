import 'dart:async';

import 'package:finora_accounts/l10n/generated/accounts_localizations.dart';
import 'package:finora_accounts/src/domain/entities/account.dart';
import 'package:finora_accounts/src/domain/services/balance_history.dart';
import 'package:finora_accounts/src/presentation/bloc/account_detail_cubit.dart';
import 'package:finora_accounts/src/presentation/navigation/accounts_navigation.dart';
import 'package:finora_accounts/src/presentation/widgets/account_card.dart';
import 'package:finora_accounts/src/presentation/widgets/account_formatting.dart';
import 'package:finora_accounts/src/presentation/widgets/account_type_presentation.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One account: balance header, 30-day balance chart and recent activity.
final class AccountDetailPage extends StatelessWidget {
  const AccountDetailPage({
    required this.createCubit,
    required this.navigation,
    required this.clock,
    super.key,
  });

  final AccountDetailCubit Function(BuildContext context) createCubit;
  final AccountsNavigation navigation;
  final Clock clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _DetailView(navigation: navigation, clock: clock),
  );
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.navigation, required this.clock});

  final AccountsNavigation navigation;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AccountsLocalizations.of(context);
    return BlocBuilder<AccountDetailCubit, AccountDetailState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(switch (state) {
            AccountDetailLoaded(:final account) => account.name,
            _ => '',
          }),
        ),
        body: switch (state) {
          AccountDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          AccountDetailFailed() => ErrorState(
            message: l10n.detailLoadError,
            onRetry: context.read<AccountDetailCubit>().load,
          ),
          AccountDetailLoaded() => _Loaded(
            state: state,
            navigation: navigation,
            clock: clock,
          ),
        },
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.state,
    required this.navigation,
    required this.clock,
  });

  final AccountDetailLoaded state;
  final AccountsNavigation navigation;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AccountsLocalizations.of(context);
    final account = state.account;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: FinoraSpacing.huge + MediaQuery.paddingOf(context).bottom,
      ),
      child: ContentWidth(
        child: StaggeredColumn(
          spacing: FinoraSpacing.lg,
          children: [
            const SizedBox(height: FinoraSpacing.lg),
            _Header(
              key: const ValueKey('header'),
              account: account,
              now: clock.now(),
            ),
            _HistoryCard(
              key: const ValueKey('history'),
              account: account,
              history: state.history,
              loading: state.isLoadingActivity,
            ),
            Column(
              key: const ValueKey('activity'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.recentActivity,
                  actionLabel: state.recent.isEmpty ? null : l10n.viewAll,
                  onAction: state.recent.isEmpty
                      ? null
                      : () => navigation.openAccountTransactions(account),
                ),
                _Activity(state: state, navigation: navigation, clock: clock),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.account, required this.now, super.key});

  final Account account;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = AccountFormatting.of(context);
    final l10n = format.l10n;
    final tint = colors.chartColor(account.colorIndex);
    final change = account.changeSinceOpening;
    final balanceText = format.money.format(account.balance);

    return FinoraCard(
      style: FinoraCardStyle.filled,
      padding: const EdgeInsets.all(FinoraSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: FinoraSpacing.md,
            children: [
              Hero(
                tag: AccountCard.heroTag(account),
                child: FinoraAvatar(
                  icon: account.type.icon,
                  seed: account.colorIndex,
                  size: 52,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${account.institution} · '
                      '${l10n.endingIn(account.maskedNumber)}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: FinoraSpacing.xxs),
                    FinoraBadge(
                      label: account.type.label(l10n),
                      icon: account.type.icon,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: FinoraSpacing.xl),
          AnimatedCount(
            value: account.balance.minorUnits,
            builder: (context, value) => Text(
              format.money.format(
                Money(minorUnits: value, currency: account.currency),
              ),
              style: FinoraTypography.numeric(
                context.textTheme.displaySmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: account.balance.isNegative ? colors.expense : tint,
                ),
              ),
              semanticsLabel: balanceText,
            ),
          ),
          const SizedBox(height: FinoraSpacing.sm),
          Wrap(
            spacing: FinoraSpacing.sm,
            runSpacing: FinoraSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TrendDelta(
                sign: change.minorUnits.sign,
                formattedAmount: format.money.format(change.abs),
                positiveIsGood: !account.isLiability,
              ),
              Text(
                l10n.sinceOpening,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: FinoraSpacing.xs),
          Text(
            l10n.updated(format.relativeTime(account.lastUpdated, now: now)),
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  const _HistoryCard({
    required this.account,
    required this.history,
    required this.loading,
    super.key,
  });

  final Account account;
  final List<BalancePoint> history;
  final bool loading;

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  ChartPoint? _focused;

  @override
  void didUpdateWidget(covariant _HistoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.history != widget.history) _focused = null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = AccountFormatting.of(context);
    final l10n = format.l10n;
    final history = widget.history;
    final tint = colors.chartColor(widget.account.colorIndex);

    final points = <ChartPoint>[
      for (var i = 0; i < history.length; i++)
        ChartPoint(
          x: history.length == 1 ? 0.5 : i / (history.length - 1),
          y: history[i].balance.toDouble,
          label: l10n.balanceOn(
            format.money.format(history[i].balance),
            format.shortDate(history[i].day),
          ),
        ),
    ];

    final title = Text(
      l10n.balanceHistory,
      style: context.textTheme.titleMedium,
    );
    final range = FinoraBadge(label: l10n.lastThirtyDays);
    return FinoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The range badge drops under the title once text is large.
          if (FinoraTextScale.of(context).isLarge)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FinoraSpacing.xs,
              children: [title, range],
            )
          else
            Row(
              spacing: FinoraSpacing.sm,
              children: [
                Expanded(child: title),
                range,
              ],
            ),
          const SizedBox(height: FinoraSpacing.xs),
          AnimatedSwitcher(
            duration: MotionPreferences.resolve(context, FinoraMotion.fast),
            child: Text(
              // A blank line keeps the chart from jumping when a point is
              // focused.
              _focused?.label ?? ' ',
              key: ValueKey(_focused?.label),
              style: FinoraTypography.numeric(
                context.textTheme.bodySmall!.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: FinoraSpacing.sm),
          if (widget.loading && history.isEmpty)
            const SkeletonGroup(
              child: FinoraSkeleton(height: 160, radius: FinoraRadii.lg),
            )
          else if (history.isEmpty)
            SizedBox(
              height: 160,
              child: Center(
                child: Text(
                  l10n.noActivityTitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
            )
          else
            LineChart(
              points: points,
              color: tint,
              onPointFocused: (point) => setState(() => _focused = point),
              semanticLabel: l10n.historySemantics(
                format.shortDate(history.first.day),
                format.shortDate(history.last.day),
              ),
            ),
        ],
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity({
    required this.state,
    required this.navigation,
    required this.clock,
  });

  final AccountDetailLoaded state;
  final AccountsNavigation navigation;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AccountsLocalizations.of(context);
    if (state.isLoadingActivity && state.recent.isEmpty) {
      return SkeletonGroup(
        child: Column(
          spacing: FinoraSpacing.sm,
          children: [
            for (var i = 0; i < 3; i++)
              const FinoraSkeleton(height: 64, radius: FinoraRadii.lg),
          ],
        ),
      );
    }
    if (state.activityUnavailable) {
      return ErrorState(
        compact: true,
        message: l10n.activityUnavailable,
        onRetry: context.read<AccountDetailCubit>().retryActivity,
      );
    }
    if (state.recent.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.noActivityTitle,
        message: l10n.noActivityMessage,
      );
    }
    return FinoraCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, transaction) in state.recent.indexed) ...[
            if (index > 0) const Divider(height: 1),
            TransactionTile(
              transaction: transaction,
              dateRelativeTo: clock.now(),
              onTap: () => navigation.openTransaction(transaction),
            ),
          ],
        ],
      ),
    );
  }
}
