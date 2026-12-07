import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_widgetbook/src/use_cases/support.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

final tokenUseCases = <WidgetbookNode>[
  WidgetbookComponent(
    name: 'Colours',
    useCases: [
      WidgetbookUseCase(
        name: 'Semantic palette',
        builder: (context) => onPage(const _ColourGrid()),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Typography',
    useCases: [
      WidgetbookUseCase(
        name: 'Type scale',
        builder: (context) => onPage(const _TypeScale()),
      ),
    ],
  ),
];

class _ColourGrid extends StatelessWidget {
  const _ColourGrid();

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final swatches = <String, Color>{
      'background': colors.background,
      'surface': colors.surface,
      'surfaceElevated': colors.surfaceElevated,
      'surfaceMuted': colors.surfaceMuted,
      'border': colors.border,
      'textPrimary': colors.textPrimary,
      'textSecondary': colors.textSecondary,
      'textMuted': colors.textMuted,
      'accent': colors.accent,
      'accentSoft': colors.accentSoft,
      'income': colors.income,
      'incomeSoft': colors.incomeSoft,
      'expense': colors.expense,
      'expenseSoft': colors.expenseSoft,
      'warning': colors.warning,
      'warningSoft': colors.warningSoft,
      'info': colors.info,
      'infoSoft': colors.infoSoft,
      for (final (i, c) in colors.chartSeries.indexed) 'chart $i': c,
    };
    return Wrap(
      spacing: FinoraSpacing.md,
      runSpacing: FinoraSpacing.md,
      children: [
        for (final entry in swatches.entries)
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FinoraSpacing.xs,
              children: [
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: entry.value,
                    borderRadius: FinoraRadii.control,
                    border: Border.all(color: colors.border),
                  ),
                ),
                Text(entry.key, style: context.textTheme.labelSmall),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final t = context.textTheme;
    final styles = <String, TextStyle?>{
      'displayLarge': t.displayLarge,
      'displayMedium': t.displayMedium,
      'headlineLarge': t.headlineLarge,
      'headlineMedium': t.headlineMedium,
      'headlineSmall': t.headlineSmall,
      'titleLarge': t.titleLarge,
      'titleMedium': t.titleMedium,
      'bodyLarge': t.bodyLarge,
      'bodyMedium': t.bodyMedium,
      'bodySmall': t.bodySmall,
      'labelLarge': t.labelLarge,
      'labelMedium': t.labelMedium,
      'labelSmall': t.labelSmall,
    };
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FinoraSpacing.md,
        children: [
          for (final entry in styles.entries)
            Text('${entry.key} · Finora £1,234.56', style: entry.value),
          Text(
            'numeric · 1,234,567.89',
            style: FinoraTypography.numeric(t.headlineMedium!),
          ),
        ],
      ),
    );
  }
}
