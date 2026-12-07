import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

enum FinoraBadgeTone { neutral, accent, success, danger, warning, info }

/// Small status pill. The label wraps rather than truncates, so it stays
/// readable at accessibility text sizes; place badges in a `Wrap`.
final class FinoraBadge extends StatelessWidget {
  const FinoraBadge({
    required this.label,
    super.key,
    this.tone = FinoraBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final FinoraBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final (Color background, Color foreground) = switch (tone) {
      FinoraBadgeTone.neutral => (colors.surfaceMuted, colors.textSecondary),
      FinoraBadgeTone.accent => (colors.accentSoft, colors.accent),
      FinoraBadgeTone.success => (colors.incomeSoft, colors.income),
      FinoraBadgeTone.danger => (colors.expenseSoft, colors.expense),
      FinoraBadgeTone.warning => (colors.warningSoft, colors.warning),
      FinoraBadgeTone.info => (colors.infoSoft, colors.info),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: FinoraRadii.chip,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FinoraSpacing.sm + FinoraSpacing.xs,
          vertical: FinoraSpacing.xs + FinoraSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: FinoraSpacing.xs,
          children: [
            if (icon != null) Icon(icon, size: 14, color: foreground),
            Flexible(
              child: Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
