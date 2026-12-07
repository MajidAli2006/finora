import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_summary.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_formatting.dart';
import 'package:flutter/material.dart';

/// Bars per day with the tapped day's figure above the chart.
final class DailySpendChart extends StatefulWidget {
  const DailySpendChart({required this.summary, super.key});

  final SpendingSummary summary;

  @override
  State<DailySpendChart> createState() => _DailySpendChartState();
}

class _DailySpendChartState extends State<DailySpendChart> {
  int? _focused;

  @override
  void didUpdateWidget(DailySpendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.summary.range != widget.summary.range) _focused = null;
  }

  @override
  Widget build(BuildContext context) {
    final format = SpendingFormatting.of(context);
    final l10n = format.l10n;
    final colors = context.finoraColors;
    final days = widget.summary.dailySpend;
    final focused = _focused == null || _focused! >= days.length
        ? null
        : days[_focused!];
    final peak = days.fold(
      Money.zero(widget.summary.currency),
      (max, d) => d.total > max ? d.total : max,
    );
    // Long ranges get a label every few bars so the axis stays legible.
    final labelEvery = days.length > 45 ? 14 : (days.length > 14 ? 7 : 1);
    return FinoraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailySpend,
                  style: context.textTheme.titleMedium,
                ),
              ),
              AnimatedSwitcher(
                duration: MotionPreferences.resolve(context, FinoraMotion.fast),
                child: focused == null
                    ? const SizedBox.shrink(key: ValueKey('none'))
                    : Text(
                        '${format.shortDate(focused.day)} · '
                        '${format.money.format(focused.total)}',
                        key: ValueKey(focused.day),
                        style: FinoraTypography.numeric(
                          context.textTheme.labelLarge!,
                        ).copyWith(color: colors.textSecondary),
                      ),
              ),
            ],
          ),
          const SizedBox(height: FinoraSpacing.md),
          Semantics(
            label: l10n.dailyChartSemantics(format.money.format(peak)),
            child: BarChart(
              segments: [
                for (final (index, day) in days.indexed)
                  ChartSegment(
                    label: index % labelEvery == 0
                        ? format.dayOfMonth(day.day)
                        : '',
                    value: day.total.minorUnits.toDouble(),
                    formattedValue: format.money.format(day.total),
                  ),
              ],
              highlightIndex: _focused,
              onBarTap: (index) =>
                  setState(() => _focused = _focused == index ? null : index),
              color: colors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
