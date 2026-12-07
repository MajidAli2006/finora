import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_formatting.dart';
import 'package:flutter/material.dart';

/// Headline figures: spent (with change against the previous period),
/// income, daily average and savings rate.
final class SpendingOverview extends StatelessWidget {
  const SpendingOverview({
    required this.summary,
    required this.spentChange,
    super.key,
  });

  final SpendingSummary summary;
  final Money? spentChange;

  @override
  Widget build(BuildContext context) {
    final format = SpendingFormatting.of(context);
    final l10n = format.l10n;
    final colors = context.finoraColors;
    final change = spentChange;
    final rate = summary.savingsRate;
    final tiles = [
      StatTile(
        caption: l10n.spent,
        value: format.money.format(summary.totalSpent),
        icon: Icons.south_west_rounded,
        iconColor: colors.expense,
        trailing: change == null || change.isZero
            ? null
            : TrendDelta(
                sign: change.isNegative ? -1 : 1,
                formattedAmount: format.money.compact(change.abs),
                positiveIsGood: false,
              ),
      ),
      StatTile(
        caption: l10n.income,
        value: format.money.format(summary.totalIncome),
        icon: Icons.north_east_rounded,
        iconColor: colors.income,
      ),
      StatTile(
        caption: l10n.perDay,
        value: format.money.format(summary.averagePerDay),
        icon: Icons.today_outlined,
        iconColor: colors.info,
      ),
      StatTile(
        caption: l10n.savingsRate,
        value: rate == null ? '—' : format.percent(rate),
        icon: Icons.savings_outlined,
        iconColor: rate != null && rate < 0 ? colors.expense : colors.accent,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // Rows of equal-height tiles rather than a fixed-ratio grid, so a
        // long caption or a large figure grows the row instead of clipping.
        // Large text gets one tile per row so figures never wrap mid-number.
        final large = FinoraTextScale.of(context).isLarge;
        final perRow = large
            ? 1
            : constraints.maxWidth >= 720
            ? 4
            : 2;
        return Column(
          spacing: FinoraSpacing.md,
          children: [
            for (var i = 0; i < tiles.length; i += perRow)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: FinoraSpacing.md,
                  children: [
                    for (final tile in tiles.skip(i).take(perRow))
                      Expanded(child: tile),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
