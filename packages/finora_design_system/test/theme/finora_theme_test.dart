import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both themes carry the FinoraColors extension', () {
    for (final theme in [FinoraTheme.light(), FinoraTheme.dark()]) {
      final colors = theme.extension<FinoraColors>();
      expect(colors, isNotNull);
      expect(theme.colorScheme.primary, colors!.accent);
      expect(theme.scaffoldBackgroundColor, colors.background);
    }
    expect(FinoraTheme.light().brightness, Brightness.light);
    expect(FinoraTheme.dark().brightness, Brightness.dark);
  });

  test('forSign picks income, expense or neutral text colour', () {
    final colors = FinoraTheme.light().extension<FinoraColors>()!;
    expect(colors.forSign(1), colors.income);
    expect(colors.forSign(-1), colors.expense);
    expect(colors.forSign(0), colors.textPrimary);
  });

  test('chartColor wraps around the series palette', () {
    final colors = FinoraTheme.light().extension<FinoraColors>()!;
    final count = colors.chartSeries.length;
    expect(colors.chartColor(count), colors.chartSeries.first);
    expect(colors.chartColor(count + 1), colors.chartSeries[1]);
  });

  test('lerp interpolates every channel, including the chart series', () {
    final light = FinoraTheme.light().extension<FinoraColors>()!;
    final dark = FinoraTheme.dark().extension<FinoraColors>()!;
    final mid = light.lerp(dark, 0.5);
    expect(mid.background, Color.lerp(light.background, dark.background, 0.5));
    expect(mid.chartSeries.length, light.chartSeries.length);
    expect(light.lerp(null, 0.5), same(light));
  });

  test('numeric style enables tabular figures', () {
    final style = FinoraTypography.numeric(const TextStyle(fontSize: 20));
    expect(style.fontFeatures, FinoraTypography.tabularFigures);
    expect(style.fontSize, 20);
  });
}
