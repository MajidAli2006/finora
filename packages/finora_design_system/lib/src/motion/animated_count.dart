import 'dart:async';

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/widgets.dart';

/// Animates an integer from its previous value to [value] whenever [value]
/// changes, rendering through [builder]. Used for balances and totals.
///
/// On first appearance the number counts up from zero; when the platform
/// asks for reduced motion it renders the final value at once.
final class AnimatedCount extends StatefulWidget {
  const AnimatedCount({
    required this.value,
    required this.builder,
    super.key,
    this.duration = FinoraMotion.emphasis,
    this.curve = FinoraMotion.emphasised,
  });

  final int value;
  final Widget Function(BuildContext context, int value) builder;
  final Duration duration;
  final Curve curve;

  @override
  State<AnimatedCount> createState() => _AnimatedCountState();
}

class _AnimatedCountState extends State<AnimatedCount>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;
  var _hasAppeared = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = AlwaysStoppedAnimation(widget.value.toDouble());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasAppeared) return;
    _hasAppeared = true;
    if (widget.value != 0 && !MotionPreferences.reduceMotion(context)) {
      _animateTo(widget.value, from: 0);
    }
  }

  @override
  void didUpdateWidget(AnimatedCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    _animateTo(widget.value, from: _animation.value);
  }

  void _animateTo(int target, {required double from}) {
    _animation = Tween<double>(
      begin: from,
      end: target.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));
    _controller.duration = MotionPreferences.resolve(context, widget.duration);
    unawaited(_controller.forward(from: 0));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _animation,
    builder: (context, _) => widget.builder(context, _animation.value.round()),
  );
}
