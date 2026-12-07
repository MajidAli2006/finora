import 'package:finora_design_system/src/motion/shimmer.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:flutter/material.dart';

/// A placeholder block. Wrap a group in [Shimmer] once; each block is a
/// plain painted box, so a loading screen is cheap.
final class FinoraSkeleton extends StatelessWidget {
  const FinoraSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = FinoraRadii.sm,
  });

  const FinoraSkeleton.circle({required double size, super.key})
    : width = size,
      height = size,
      radius = FinoraRadii.pill;

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.finoraColors.skeletonBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    ),
  );
}

/// Convenience: a shimmering group with the loading semantics announced once.
final class SkeletonGroup extends StatelessWidget {
  const SkeletonGroup({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.dsL10n.loading,
    liveRegion: true,
    child: Shimmer(child: child),
  );
}
