import 'package:flutter/painting.dart';

/// Layered, tinted shadows. Ambient is the theme's shadow colour; [glow]
/// takes the surface's own colour so brand elements cast coloured light.
abstract final class FinoraShadows {
  static List<BoxShadow> soft(Color ambient) => [
    BoxShadow(
      color: ambient.withValues(alpha: 0.05),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: ambient.withValues(alpha: 0.04),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> raised(Color ambient) => [
    BoxShadow(
      color: ambient.withValues(alpha: 0.16),
      blurRadius: 40,
      offset: const Offset(0, 18),
    ),
    BoxShadow(
      color: ambient.withValues(alpha: 0.06),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> glow(Color tint) => [
    BoxShadow(
      color: tint.withValues(alpha: 0.32),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
  ];
}
