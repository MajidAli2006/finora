import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/src/presentation/widgets/spending_formatting.dart';
import 'package:flutter/material.dart';

final class ForecastCard extends StatelessWidget {
  const ForecastCard({required this.forecast, super.key});

  /// Null when the pace is not yet meaningful.
  final Money? forecast;

  @override
  Widget build(BuildContext context) {
    final format = SpendingFormatting.of(context);
    final l10n = format.l10n;
    final colors = context.finoraColors;
    final amount = forecast;
    return FinoraCard(
      style: FinoraCardStyle.filled,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.insights_rounded, color: colors.accent),
          const SizedBox(width: FinoraSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.forecastTitle, style: context.textTheme.titleMedium),
                const SizedBox(height: FinoraSpacing.xs),
                Text(
                  amount == null
                      ? l10n.forecastTooEarly
                      : l10n.forecastBody(format.money.format(amount)),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
