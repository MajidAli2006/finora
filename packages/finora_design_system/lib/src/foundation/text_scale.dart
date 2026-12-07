import 'package:flutter/widgets.dart';

/// Facts about the user's text size, read with `FinoraTextScale.of(context)`.
///
/// Layouts that put text side by side (a title next to an amount, tiles in
/// a row) switch to stacking once text `isLarge`, so nothing is truncated
/// at accessibility sizes.
@immutable
final class FinoraTextScale {
  const FinoraTextScale(this.factor);

  factory FinoraTextScale.of(BuildContext context) =>
      FinoraTextScale(MediaQuery.textScalerOf(context).scale(1));

  /// Above this factor side-by-side layouts stack vertically.
  static const double largeThreshold = 1.5;

  /// The most display-sized text (page titles, hero figures) scales. Body
  /// text follows the user's setting in full; a title at three times its
  /// size would break mid-word on a phone, so it stops at double.
  static const double displayMax = 2;

  /// Multiplier applied to a 1px font, e.g. 3.0 at "300%".
  final double factor;

  bool get isLarge => factor >= largeThreshold;

  /// Scales a fixed dimension that holds text, capped so very large text
  /// does not push layouts off screen.
  double scale(double dimension, {double max = 1.8}) =>
      dimension * factor.clamp(1, max);
}
