import 'package:finora_design_system/src/atoms/finora_card.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:finora_design_system/src/tokens/finora_typography.dart';
import 'package:flutter/material.dart';

/// Compact metric card: icon tile, caption, big figure and an optional
/// trailing widget such as a `TrendDelta` or sparkline. Nothing truncates;
/// the tile grows with its text.
final class StatTile extends StatelessWidget {
  const StatTile({
    required this.caption,
    required this.value,
    super.key,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.style = FinoraCardStyle.outlined,
  });

  final String caption;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final FinoraCardStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final onBrand = style == FinoraCardStyle.brand;
    final captionColor = onBrand
        ? Colors.white.withValues(alpha: 0.8)
        : colors.textMuted;
    final valueColor = onBrand ? Colors.white : colors.textPrimary;
    final tint = iconColor ?? colors.accent;
    return FinoraCard(
      style: style,
      onTap: onTap,
      semanticLabel: '$caption, $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: FinoraSpacing.sm,
        children: [
          if (icon != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: onBrand
                    ? Colors.white.withValues(alpha: 0.18)
                    : tint.withValues(alpha: context.isDark ? 0.22 : 0.12),
                borderRadius: FinoraRadii.tile,
              ),
              child: Padding(
                padding: const EdgeInsets.all(FinoraSpacing.sm),
                child: Icon(
                  icon,
                  size: 18,
                  color: onBrand ? Colors.white : tint,
                ),
              ),
            ),
          Text(
            caption,
            style: context.textTheme.labelMedium?.copyWith(
              color: captionColor,
            ),
          ),
          Text(
            value,
            style: FinoraTypography.numeric(
              context.textTheme.headlineSmall!.copyWith(color: valueColor),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
