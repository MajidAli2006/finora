import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:flutter/material.dart';

enum FinoraAvatarShape { circle, squircle }

/// Initials or icon avatar on a tinted tile. [seed] picks a stable colour so
/// the same merchant always gets the same tint. Icons sit on a squircle and
/// initials on a circle unless [shape] says otherwise.
final class FinoraAvatar extends StatelessWidget {
  const FinoraAvatar({
    super.key,
    this.initials,
    this.icon,
    this.seed = 0,
    this.size = 44,
    this.semanticLabel,
    this.shape,
  }) : assert(
         initials != null || icon != null,
         'Provide initials or an icon',
       );

  final String? initials;
  final IconData? icon;
  final int seed;
  final double size;
  final String? semanticLabel;
  final FinoraAvatarShape? shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final tint = colors.chartColor(seed);
    final resolvedShape =
        shape ??
        (icon != null ? FinoraAvatarShape.squircle : FinoraAvatarShape.circle);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tint.withValues(alpha: context.isDark ? 0.3 : 0.2),
                tint.withValues(alpha: context.isDark ? 0.18 : 0.1),
              ],
            ),
            shape: resolvedShape == FinoraAvatarShape.circle
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius: resolvedShape == FinoraAvatarShape.circle
                ? null
                : BorderRadius.circular(size * 0.32),
          ),
          child: Center(
            child: icon != null
                ? Icon(icon, size: size * 0.5, color: tint)
                : Text(
                    initials!.toUpperCase(),
                    // Sized from the avatar, not the user's text setting:
                    // scaled initials would spill out of the shape.
                    textScaler: TextScaler.noScaling,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: tint,
                      fontSize: size * 0.36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
