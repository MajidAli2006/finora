import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/l10n/generated/spending_insights_localizations.dart';
import 'package:finora_spending_insights/src/domain/entities/spending_period.dart';
import 'package:flutter/material.dart';

final class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final SpendingPeriod selected;
  final ValueChanged<SpendingPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = SpendingInsightsLocalizations.of(context);
    return SegmentedControl<SpendingPeriod>(
      options: [
        SegmentOption(
          value: SpendingPeriod.thisMonth,
          label: l10n.periodThisMonth,
        ),
        SegmentOption(
          value: SpendingPeriod.lastMonth,
          label: l10n.periodLastMonth,
        ),
        SegmentOption(
          value: SpendingPeriod.lastThreeMonths,
          label: l10n.periodLastThreeMonths,
        ),
      ],
      selected: selected,
      onChanged: onChanged,
    );
  }
}
