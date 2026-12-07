import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_transactions/src/domain/entities/transaction.dart';
import 'package:finora_transactions/src/presentation/widgets/category_presentation.dart';
import 'package:finora_transactions/src/presentation/widgets/transaction_formatting.dart';
import 'package:flutter/material.dart';

/// One row of the list. Also used by other features (accounts, dashboard)
/// for their "recent activity" sections.
final class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    super.key,
    this.onTap,
    this.dateRelativeTo,
  });

  final Transaction transaction;
  final VoidCallback? onTap;

  /// When set, the subtitle shows the day ("Today", "Yesterday", a date)
  /// relative to this instant instead of the time of day. Lists that are
  /// not grouped by day pass the clock's current time here.
  final DateTime? dateRelativeTo;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final format = TransactionFormatting.of(context);
    final amountText = format.signedAmount(transaction.amount);
    final subtitle = [
      transaction.category.label(format.l10n),
      if (dateRelativeTo case final now?)
        format.dayLabel(transaction.date, now: now)
      else
        format.time(transaction.date),
    ].join(' · ');

    return Semantics(
      label: format.l10n.transactionSemantics(
        transaction.merchant,
        amountText,
        format.fullDate(transaction.date),
      ),
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: FinoraListTile(
        onTap: onTap,
        leading: Hero(
          tag: 'transaction-avatar-${transaction.id}',
          child: FinoraAvatar(
            icon: transaction.category.icon,
            seed: transaction.category.index,
          ),
        ),
        title: transaction.merchant,
        subtitle: subtitle,
        trailing: Text(
          amountText,
          style: FinoraTypography.numeric(
            context.textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.w600,
              color: transaction.isIncome ? colors.income : colors.textPrimary,
            ),
          ),
        ),
        trailingSubtitle: transaction.isPending ? format.l10n.pending : null,
      ),
    );
  }
}
