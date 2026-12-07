import 'package:flutter/material.dart';

/// Semantic colours that Material's [ColorScheme] does not name. Widgets read
/// these through `context.finoraColors` and never touch the palette.
@immutable
final class FinoraColors extends ThemeExtension<FinoraColors> {
  const FinoraColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.income,
    required this.incomeSoft,
    required this.expense,
    required this.expenseSoft,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.infoSoft,
    required this.accent,
    required this.accentSoft,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.shadow,
    required this.chartSeries,
    required this.brandGradient,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color income;
  final Color incomeSoft;
  final Color expense;
  final Color expenseSoft;
  final Color warning;
  final Color warningSoft;
  final Color info;
  final Color infoSoft;
  final Color accent;
  final Color accentSoft;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color shadow;
  final List<Color> chartSeries;
  final Gradient brandGradient;

  /// Colour for a signed amount: income for positive, expense for negative,
  /// primary text for zero.
  Color forSign(int sign) => switch (sign) {
    > 0 => income,
    < 0 => expense,
    _ => textPrimary,
  };

  Color chartColor(int index) => chartSeries[index % chartSeries.length];

  @override
  FinoraColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? income,
    Color? incomeSoft,
    Color? expense,
    Color? expenseSoft,
    Color? warning,
    Color? warningSoft,
    Color? info,
    Color? infoSoft,
    Color? accent,
    Color? accentSoft,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? shadow,
    List<Color>? chartSeries,
    Gradient? brandGradient,
  }) => FinoraColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    income: income ?? this.income,
    incomeSoft: incomeSoft ?? this.incomeSoft,
    expense: expense ?? this.expense,
    expenseSoft: expenseSoft ?? this.expenseSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    info: info ?? this.info,
    infoSoft: infoSoft ?? this.infoSoft,
    accent: accent ?? this.accent,
    accentSoft: accentSoft ?? this.accentSoft,
    skeletonBase: skeletonBase ?? this.skeletonBase,
    skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    shadow: shadow ?? this.shadow,
    chartSeries: chartSeries ?? this.chartSeries,
    brandGradient: brandGradient ?? this.brandGradient,
  );

  @override
  FinoraColors lerp(FinoraColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return FinoraColors(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceElevated: c(surfaceElevated, other.surfaceElevated),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      border: c(border, other.border),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textMuted: c(textMuted, other.textMuted),
      income: c(income, other.income),
      incomeSoft: c(incomeSoft, other.incomeSoft),
      expense: c(expense, other.expense),
      expenseSoft: c(expenseSoft, other.expenseSoft),
      warning: c(warning, other.warning),
      warningSoft: c(warningSoft, other.warningSoft),
      info: c(info, other.info),
      infoSoft: c(infoSoft, other.infoSoft),
      accent: c(accent, other.accent),
      accentSoft: c(accentSoft, other.accentSoft),
      skeletonBase: c(skeletonBase, other.skeletonBase),
      skeletonHighlight: c(skeletonHighlight, other.skeletonHighlight),
      shadow: c(shadow, other.shadow),
      chartSeries: [
        for (var i = 0; i < chartSeries.length; i++)
          c(chartSeries[i], other.chartSeries[i % other.chartSeries.length]),
      ],
      brandGradient: Gradient.lerp(brandGradient, other.brandGradient, t)!,
    );
  }
}
