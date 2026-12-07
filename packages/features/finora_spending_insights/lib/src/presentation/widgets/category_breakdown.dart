import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/l10n/generated/spending_insights_localizations.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_formatting.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';

/// Donut with a selectable legend. The centre shows the selected category
/// or the total, and the legend doubles as the drill-down into transactions.
final class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({
    required this.summary,
    required this.selectedIndex,
    required this.onSelected,
    required this.onOpenCategory,
    super.key,
  });

  final SpendingSummary summary;
  final int? selectedIndex;
  final ValueChanged<int?> onSelected;
  final ValueChanged<TransactionCategory> onOpenCategory;

  @override
  Widget build(BuildContext context) {
    final format = SpendingFormatting.of(context);
    final l10n = format.l10n;
    final transactionsL10n = TransactionsLocalizations.of(context);
    final colors = context.finoraColors;
    final categories = summary.byCategory;
    final selected =
        selectedIndex == null || selectedIndex! >= categories.length
        ? null
        : categories[selectedIndex!];
    final segments = [
      for (final entry in categories)
        ChartSegment(
          label: entry.category.label(transactionsL10n),
          value: entry.total.minorUnits.toDouble(),
          formattedValue: format.money.format(entry.total),
        ),
    ];
    final wide = FinoraLayout.of(context).sizeClass != WindowSizeClass.compact;

    final donut = DonutChart(
      segments: segments,
      selectedIndex: selectedIndex,
      onSegmentSelected: onSelected,
      // The hole is a fixed size, so the centre label scales down to fit at
      // large text sizes; the legend below carries the same figures at
      // full size.
      center: AnimatedSwitcher(
        duration: MotionPreferences.resolve(context, FinoraMotion.fast),
        child: FittedBox(
          key: ValueKey(selected?.category),
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                selected == null
                    ? l10n.allCategories
                    : selected.category.label(transactionsL10n),
                style: context.textTheme.labelMedium?.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              Text(
                format.money.compact(selected?.total ?? summary.totalSpent),
                style: FinoraTypography.numeric(context.textTheme.titleLarge!),
              ),
            ],
          ),
        ),
      ),
    );

    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in categories.indexed)
          _LegendRow(
            entry: entry,
            label: entry.category.label(transactionsL10n),
            color: colors.chartColor(index),
            selected: selectedIndex == index,
            dimmed: selectedIndex != null && selectedIndex != index,
            amount: format.money.format(entry.total),
            share: l10n.share(format.percent(entry.share)),
            onTap: () => onSelected(index),
            onOpen: () => onOpenCategory(entry.category),
            l10n: l10n,
          ),
      ],
    );

    return FinoraCard(
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                donut,
                const SizedBox(width: FinoraSpacing.xl),
                Expanded(child: legend),
              ],
            )
          : Column(
              children: [
                donut,
                const SizedBox(height: FinoraSpacing.lg),
                legend,
              ],
            ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.entry,
    required this.label,
    required this.color,
    required this.selected,
    required this.dimmed,
    required this.amount,
    required this.share,
    required this.onTap,
    required this.onOpen,
    required this.l10n,
  });

  final CategorySpend entry;
  final String label;
  final Color color;
  final bool selected;
  final bool dimmed;
  final String amount;
  final String share;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  final SpendingInsightsLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: MotionPreferences.resolve(context, FinoraMotion.fast),
      opacity: dimmed ? 0.45 : 1,
      child: FinoraListTile(
        selected: selected,
        padding: const EdgeInsets.symmetric(vertical: FinoraSpacing.xs),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: FinoraRadii.control,
          ),
          child: Icon(entry.category.icon, color: color, size: 20),
        ),
        title: label,
        subtitle: share,
        trailing: Text(
          amount,
          style: FinoraTypography.numeric(context.textTheme.bodyMedium!),
        ),
        trailingSubtitle: selected ? l10n.seeTransactions : null,
        onTap: selected ? onOpen : onTap,
      ),
    );
  }
}
