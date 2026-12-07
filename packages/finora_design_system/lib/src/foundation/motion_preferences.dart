import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/widgets.dart';

/// Honours the platform "reduce motion" setting. Decorative motion collapses
/// to an instant change; functional motion (progress) is kept.
abstract final class MotionPreferences {
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Returns [duration], or [FinoraMotion.instant] when motion is reduced.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduceMotion(context) ? FinoraMotion.instant : duration;
}
