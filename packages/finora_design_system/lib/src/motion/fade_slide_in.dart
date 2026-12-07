import 'dart:async';

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/widgets.dart';

/// Entrance animation: fades in while sliding from [offset]. Owns and
/// disposes its controller; [delay] enables manual staggering.
final class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    required this.child,
    super.key,
    this.delay = Duration.zero,
    this.duration = FinoraMotion.slow,
    this.offset = const Offset(0, 0.08),
    this.curve = FinoraMotion.enter,
    this.animate = true,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  /// When false the child is shown settled straight away. Lists pass this
  /// for rows that arrive after the screen was revealed, so paging and
  /// refreshes never re-play the entrance.
  final bool animate;

  /// Fraction of the child's size to travel.
  final Offset offset;
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: widget.offset,
    end: Offset.zero,
  ).animate(_opacity);

  @override
  void initState() {
    super.initState();
    if (!widget.animate) {
      _controller.value = 1;
      return;
    }
    if (widget.delay == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) unawaited(_controller.forward());
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPreferences.reduceMotion(context)) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _opacity,
    child: SlideTransition(position: _slide, child: widget.child),
  );
}
