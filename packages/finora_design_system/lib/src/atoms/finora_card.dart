import 'package:finora_design_system/src/motion/press_scale.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_shadows.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Surface treatments, from quiet to loud.
///
/// * [outlined]: the default content card, a hairline border on a soft
///   shadow.
/// * [elevated]: lifted off the page for things that float (sheets, popovers).
/// * [filled]: a quiet tinted block for secondary information.
/// * [glass]: translucent surface for chrome that sits over content.
/// * [brand]: the gradient hero with a gloss highlight.
enum FinoraCardStyle { outlined, elevated, filled, glass, brand }

/// Surface container. Interactive when [onTap] is set: ripple, press scale
/// and button semantics come for free.
final class FinoraCard extends StatelessWidget {
  const FinoraCard({
    required this.child,
    super.key,
    this.style = FinoraCardStyle.outlined,
    this.padding = const EdgeInsets.all(FinoraSpacing.lg),
    this.borderRadius = FinoraRadii.card,
    this.onTap,
    this.semanticLabel,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final FinoraCardStyle style;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final decoration = switch (style) {
      FinoraCardStyle.outlined => BoxDecoration(
        color: colors.surface,
        borderRadius: borderRadius,
        border: Border.all(color: colors.border),
        boxShadow: FinoraShadows.soft(colors.shadow),
      ),
      FinoraCardStyle.elevated => BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: borderRadius,
        boxShadow: FinoraShadows.raised(colors.shadow),
      ),
      FinoraCardStyle.filled => BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: borderRadius,
      ),
      FinoraCardStyle.glass => BoxDecoration(
        color: colors.surface.withValues(alpha: context.isDark ? 0.72 : 0.8),
        borderRadius: borderRadius,
        border: Border.all(color: colors.border.withValues(alpha: 0.8)),
        boxShadow: FinoraShadows.soft(colors.shadow),
      ),
      FinoraCardStyle.brand => BoxDecoration(
        gradient: colors.brandGradient,
        borderRadius: borderRadius,
        boxShadow: FinoraShadows.glow(colors.accent),
      ),
    };

    Widget content = Padding(padding: padding, child: child);
    if (style == FinoraCardStyle.brand) {
      content = Stack(
        children: [
          const Positioned.fill(child: _BrandGloss()),
          content,
        ],
      );
    }
    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: content,
        ),
      );
    }

    final card = DecoratedBox(
      decoration: decoration,
      child: ClipRRect(
        clipBehavior: clipBehavior,
        borderRadius: borderRadius,
        child: content,
      ),
    );

    if (onTap == null) {
      return semanticLabel == null
          ? card
          : Semantics(label: semanticLabel, container: true, child: card);
    }
    return Semantics(
      button: true,
      label: semanticLabel,
      container: true,
      child: PressScale(child: card),
    );
  }
}

/// Soft light falling on the top-left corner plus two blurred orbs: the
/// gloss that makes the gradient read as a surface rather than a flat fill.
class _BrandGloss extends StatelessWidget {
  const _BrandGloss();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.9, -1.1),
                  radius: 1.3,
                  colors: [
                    Colors.white.withValues(alpha: 0.26),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            top: -60,
            right: -40,
            child: _Orb(size: 180, alpha: 0.16),
          ),
          const Positioned(
            bottom: -70,
            right: 60,
            child: _Orb(size: 140, alpha: 0.1),
          ),
        ],
      ),
    ),
  );
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );
}
