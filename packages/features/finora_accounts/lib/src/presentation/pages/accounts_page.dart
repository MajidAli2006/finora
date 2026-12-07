import 'dart:async';

import 'package:finora_accounts/l10n/generated/accounts_localizations.dart';
import 'package:finora_accounts/src/presentation/bloc/accounts_cubit.dart';
import 'package:finora_accounts/src/presentation/bloc/accounts_state.dart';
import 'package:finora_accounts/src/presentation/navigation/accounts_navigation.dart';
import 'package:finora_accounts/src/presentation/widgets/account_card.dart';
import 'package:finora_accounts/src/presentation/widgets/account_type_presentation.dart';
import 'package:finora_accounts/src/presentation/widgets/net_worth_card.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Net worth headline and every linked account grouped by type.
final class AccountsPage extends StatelessWidget {
  const AccountsPage({
    required this.createCubit,
    required this.navigation,
    super.key,
  });

  final AccountsCubit Function(BuildContext context) createCubit;
  final AccountsNavigation navigation;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _AccountsView(navigation: navigation),
  );
}

class _AccountsView extends StatelessWidget {
  const _AccountsView({required this.navigation});

  final AccountsNavigation navigation;

  Future<void> _refresh(BuildContext context) =>
      context.read<AccountsCubit>().refresh();

  @override
  Widget build(BuildContext context) {
    final l10n = AccountsLocalizations.of(context);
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
                child: ContentWidth(child: FinoraPageHeader(title: l10n.title)),
              ),
              BlocBuilder<AccountsCubit, AccountsState>(
                builder: (context, state) => switch (state.status) {
                  AccountsStatus.initial ||
                  AccountsStatus.loading => const SliverToBoxAdapter(
                    child: ContentWidth(child: _AccountsSkeleton()),
                  ),
                  AccountsStatus.failure => SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      message: l10n.loadError,
                      onRetry: context.read<AccountsCubit>().load,
                    ),
                  ),
                  AccountsStatus.success when state.accounts.isEmpty =>
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.account_balance_outlined,
                        title: l10n.emptyTitle,
                        message: l10n.emptyMessage,
                      ),
                    ),
                  AccountsStatus.success => SliverToBoxAdapter(
                    child: ContentWidth(
                      child: _Loaded(state: state, navigation: navigation),
                    ),
                  ),
                },
              ),
              const SliverBottomSpacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state, required this.navigation});

  final AccountsState state;
  final AccountsNavigation navigation;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountsCubit>();
    final l10n = AccountsLocalizations.of(context);
    final groups = state.byType.entries.toList(growable: false);
    var index = 0;
    return StaggeredColumn(
      spacing: FinoraSpacing.lg,
      children: [
        if (state.summary case final summary?)
          NetWorthCard(
            key: const ValueKey('net-worth'),
            summary: summary,
            hidden: state.balancesHidden,
            onToggleHidden: cubit.toggleBalancesHidden,
          ),
        for (final group in groups)
          Column(
            key: ValueKey(group.key),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: group.key.label(l10n)),
              for (final account in group.value) ...[
                FadeSlideIn(
                  key: ValueKey(account.id),
                  delay: FinoraMotion.stagger * (index++).clamp(0, 8),
                  child: AccountCard(
                    account: account,
                    hidden: state.balancesHidden,
                    onTap: () => navigation.openAccount(account),
                  ),
                ),
                if (account != group.value.last)
                  const SizedBox(height: FinoraSpacing.sm),
              ],
            ],
          ),
      ],
    );
  }
}

class _AccountsSkeleton extends StatelessWidget {
  const _AccountsSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FinoraSpacing.md,
      children: [
        const FinoraSkeleton(height: 168, radius: FinoraRadii.lg),
        const SizedBox(height: FinoraSpacing.sm),
        const FinoraSkeleton(width: 120, height: 20),
        for (var i = 0; i < 3; i++)
          const FinoraSkeleton(height: 80, radius: FinoraRadii.lg),
      ],
    ),
  );
}
