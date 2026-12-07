import 'dart:math' as math;

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/material.dart';

/// Circular progress for goals. Animates between values and announces the
/// percentage to assistive technology.
final class FinoraProgressRing extends StatelessWidget {
  const FinoraProgressRing({
    required this.progress,
    super.key,
    this.size = 56,
    this.strokeWidth = 6,
    this.color,
    this.child,
  }) : assert(progress >= 0 && progress <= 1, 'progress must be 0..1');

  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final percent = (progress * 100).round();
    return Semantics(
      label: context.dsL10n.percentOfTotal(percent.toString()),
      value: '$percent%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: MotionPreferences.resolve(context, FinoraMotion.emphasis),
        curve: FinoraMotion.emphasised,
        builder: (context, value, child) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            progress: value,
            trackColor: colors.surfaceMuted,
            color: color ?? colors.accent,
            strokeWidth: strokeWidth,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(child: child),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(arcRect, 0, math.pi * 2, false, track)
      ..drawArc(arcRect, -math.pi / 2, math.pi * 2 * progress, false, fill);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
