import 'package:flutter/animation.dart';

/// Durations and curves. Entrance motion is quick and decelerating; exit
/// motion is quicker still; emphasis (charts, counters) is allowed to linger.
abstract final class FinoraMotion {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration medium = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration emphasis = Duration(milliseconds: 900);

  /// Delay between items of a staggered list.
  static const Duration stagger = Duration(milliseconds: 45);

  static const Curve standard = Curves.easeInOutCubic;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasised = Curves.easeOutQuart;
  static const Curve spring = Curves.easeOutBack;
}
