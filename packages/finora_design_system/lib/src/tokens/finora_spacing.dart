/// 4pt spacing scale.
abstract final class FinoraSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Horizontal page gutter per breakpoint, see `FinoraLayout.gutter`.
  static const double gutterCompact = 16;
  static const double gutterMedium = 24;
  static const double gutterExpanded = 32;

  /// Max readable content width on large screens.
  static const double contentMaxWidth = 1120;
}
