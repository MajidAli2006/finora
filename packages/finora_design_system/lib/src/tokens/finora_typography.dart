import 'package:flutter/material.dart';

/// Type scale. The platform font is used on purpose: it renders natively on
/// every target, keeps the bundle small and keeps goldens deterministic.
///
/// Display and headline styles are heavy and tightly tracked so figures and
/// titles carry the page; body text stays relaxed for reading.
abstract final class FinoraTypography {
  static const tabularFigures = [FontFeature.tabularFigures()];

  static TextTheme textTheme(Color onSurface, Color onSurfaceMuted) {
    TextStyle style(
      double size,
      double height,
      FontWeight weight, {
      double spacing = 0,
      Color? color,
    }) => TextStyle(
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: spacing,
      color: color ?? onSurface,
    );

    return TextTheme(
      displayLarge: style(48, 56, FontWeight.w800, spacing: -1.5),
      displayMedium: style(40, 48, FontWeight.w800, spacing: -1.2),
      displaySmall: style(32, 40, FontWeight.w800, spacing: -0.8),
      headlineLarge: style(28, 36, FontWeight.w700, spacing: -0.6),
      headlineMedium: style(24, 32, FontWeight.w700, spacing: -0.4),
      headlineSmall: style(20, 28, FontWeight.w700, spacing: -0.2),
      titleLarge: style(18, 26, FontWeight.w700, spacing: -0.1),
      titleMedium: style(16, 24, FontWeight.w600),
      titleSmall: style(14, 20, FontWeight.w600),
      bodyLarge: style(16, 24, FontWeight.w400),
      bodyMedium: style(15, 22, FontWeight.w400),
      bodySmall: style(13, 18, FontWeight.w400, color: onSurfaceMuted),
      labelLarge: style(15, 20, FontWeight.w600, spacing: 0.1),
      labelMedium: style(13, 18, FontWeight.w600, spacing: 0.2),
      labelSmall: style(11, 16, FontWeight.w600, spacing: 0.6),
    );
  }

  /// Money and other figures that must align in columns.
  static TextStyle numeric(TextStyle base) =>
      base.copyWith(fontFeatures: tabularFigures);

  /// Small upper-case caption used above titles and figures.
  static TextStyle eyebrow(TextStyle base) =>
      base.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w700);
}
