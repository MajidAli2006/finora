import 'dart:async';

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/widgets.dart';

/// Shrinks the child slightly while pressed, the tactile feel modern finance
/// apps use on cards and buttons. Purely visual: tap handling stays with the
/// child so semantics and focus behave normally.
final class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    super.key,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: FinoraMotion.fast,
    reverseDuration: FinoraMotion.medium,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: widget.scale,
  ).animate(CurvedAnimation(parent: _controller, curve: FinoraMotion.standard));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press(bool down) {
    if (!widget.enabled || MotionPreferences.reduceMotion(context)) return;
    if (down) {
      unawaited(_controller.forward());
    } else {
      unawaited(_controller.reverse());
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _press(true),
    onPointerUp: (_) => _press(false),
    onPointerCancel: (_) => _press(false),
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}
