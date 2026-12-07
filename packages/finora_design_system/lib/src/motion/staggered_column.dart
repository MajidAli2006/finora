import 'package:finora_design_system/src/motion/fade_slide_in.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/widgets.dart';

/// Lays out [children] vertically, each entering slightly after the previous.
/// Children must have stable keys if the list can change.
final class StaggeredColumn extends StatelessWidget {
  const StaggeredColumn({
    required this.children,
    super.key,
    this.spacing = 0,
    this.stagger = FinoraMotion.stagger,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final double spacing;
  final Duration stagger;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: crossAxisAlignment,
    spacing: spacing,
    children: [
      for (var i = 0; i < children.length; i++)
        FadeSlideIn(
          // Derived from the child's key so the wrapper keeps its identity
          // when the list changes, without duplicating the child's own key.
          key: ValueKey<Object>(('stagger', children[i].key ?? i)),
          delay: stagger * i,
          child: children[i],
        ),
    ],
  );
}
