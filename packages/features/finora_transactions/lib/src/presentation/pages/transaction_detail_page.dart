import 'dart:async';

import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_transactions/l10n/generated/transactions_localizations.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/presentation/bloc/transaction_detail_cubit.dart';
import 'package:finora_transactions/src/presentation/widgets/category_presentation.dart';
import 'package:finora_transactions/src/presentation/widgets/transaction_formatting.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full details of one transaction with a hero from the list avatar.
final class TransactionDetailPage extends StatelessWidget {
  const TransactionDetailPage({
    required this.createCubit,
    super.key,
    this.accountName,
  });

  final TransactionDetailCubit Function(BuildContext context) createCubit;

  /// Resolved by the app from the accounts feature; optional so the page
  /// never depends on it.
  final String? accountName;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final cubit = createCubit(context);
      unawaited(cubit.load());
      return cubit;
    },
    child: _DetailView(accountName: accountName),
  );
}

class _DetailView extends StatelessWidget {
  const _DetailView({this.accountName});

  final String? accountName;

  @override
  Widget build(BuildContext context) {
    final l10n = TransactionsLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.detailTitle)),
      body: BlocBuilder<TransactionDetailCubit, TransactionDetailState>(
        builder: (context, state) => switch (state) {
          TransactionDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          TransactionDetailFailed() => ErrorState(
            message: l10n.loadError,
            onRetry: () => context.read<TransactionDetailCubit>().load(),
          ),
          TransactionDetailLoaded(:final transaction) => _Loaded(
            transaction: transaction,
            accountName: accountName,
          ),
        },
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.transaction, this.accountName});

  final Transaction transaction;
  final String? accountName;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = TransactionFormatting.of(context);
    final l10n = format.l10n;
    final amount = format.signedAmount(transaction.amount);
    return SingleChildScrollView(
      child: ContentWidth(
        child: StaggeredColumn(
          spacing: FinoraSpacing.lg,
          children: [
            const SizedBox(height: FinoraSpacing.lg),
            Column(
              key: const ValueKey('hero'),
              children: [
                Hero(
                  tag: 'transaction-avatar-${transaction.id}',
                  child: FinoraAvatar(
                    icon: transaction.category.icon,
                    seed: transaction.category.index,
                    size: 72,
                  ),
                ),
                const SizedBox(height: FinoraSpacing.md),
                Text(
                  transaction.merchant,
                  style: context.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: FinoraSpacing.xs),
                Text(
                  amount,
                  style: FinoraTypography.numeric(
                    context.textTheme.displaySmall!.copyWith(
                      color: transaction.isIncome
                          ? colors.income
                          : colors.textPrimary,
                    ),
                  ),
                  semanticsLabel: amount,
                ),
                const SizedBox(height: FinoraSpacing.sm),
                FinoraBadge(
                  label: transaction.isPending ? l10n.pending : l10n.cleared,
                  tone: transaction.isPending
                      ? FinoraBadgeTone.warning
                      : FinoraBadgeTone.success,
                  icon: transaction.isPending
                      ? Icons.schedule_rounded
                      : Icons.check_rounded,
                ),
              ],
            ),
            FinoraCard(
              key: const ValueKey('details'),
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Row(
                    label: l10n.category,
                    value: transaction.category.label(l10n),
                    icon: transaction.category.icon,
                  ),
                  const Divider(),
                  _Row(
                    label: l10n.date,
                    value: format.fullDate(transaction.date),
                    icon: Icons.calendar_today_outlined,
                  ),
                  if (accountName != null) ...[
                    const Divider(),
                    _Row(
                      label: l10n.account,
                      value: accountName!,
                      icon: Icons.account_balance_wallet_outlined,
                    ),
                  ],
                  if (transaction.note case final note?) ...[
                    const Divider(),
                    _Row(
                      label: l10n.note,
                      value: note,
                      icon: Icons.notes_rounded,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.all(FinoraSpacing.lg),
      child: Row(
        spacing: FinoraSpacing.md,
        children: [
          Icon(icon, size: 20, color: context.finoraColors.textMuted),
          Expanded(child: Text(label, style: context.textTheme.bodySmall)),
          Flexible(
            child: Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    ),
  );
}
