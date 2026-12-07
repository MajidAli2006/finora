import 'dart:async';

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:flutter/widgets.dart';

/// Sweeps a highlight across its child, used by skeleton placeholders. One
/// controller drives the whole subtree so a screen of skeletons costs one
/// ticker. Stops when reduce-motion is on.
final class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPreferences.reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) {
          final t = _controller.value;
          return LinearGradient(
            begin: Alignment(-1 + 3 * t - 1, 0),
            end: Alignment(1 + 3 * t - 1, 0),
            colors: [
              colors.skeletonBase,
              colors.skeletonHighlight,
              colors.skeletonBase,
            ],
            stops: const [0.35, 0.5, 0.65],
          ).createShader(bounds);
        },
        child: child,
      ),
    );
  }
}
