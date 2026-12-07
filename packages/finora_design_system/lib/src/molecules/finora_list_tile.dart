import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/foundation/text_scale.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Row with leading avatar, two text lines and a trailing column, the shape
/// of every transaction, account and notification row.
///
/// Text wraps instead of truncating. The trailing column keeps its own
/// width, end-aligned, so amounts line up down a list and the title takes
/// everything else; at large text sizes it moves under the title instead so
/// neither side is squeezed.
final class FinoraListTile extends StatelessWidget {
  const FinoraListTile({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingSubtitle,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(
      horizontal: FinoraSpacing.lg,
      vertical: FinoraSpacing.md,
    ),
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final String? trailingSubtitle;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final stacked = FinoraTextScale.of(context).isLarge;
    final hasTrailing = trailing != null || trailingSubtitle != null;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.xxs,
      children: [
        Text(
          title,
          style: context.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null)
          Text(subtitle!, style: context.textTheme.bodySmall),
      ],
    );

    final trailingColumn = hasTrailing
        ? Column(
            crossAxisAlignment: stacked
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            spacing: FinoraSpacing.xxs,
            children: [
              ?trailing,
              if (trailingSubtitle != null)
                Text(trailingSubtitle!, style: context.textTheme.bodySmall),
            ],
          )
        : null;

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: MotionPreferences.resolve(context, FinoraMotion.fast),
        color: selected ? colors.accentSoft : Colors.transparent,
        padding: padding,
        child: Row(
          spacing: FinoraSpacing.md,
          children: [
            ?leading,
            // The title takes the slack, which pins the trailing column to
            // the end of the row instead of leaving it adrift near the
            // middle. At large text sizes the trailing column moves under
            // the title so neither side is squeezed.
            Expanded(
              child: stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: FinoraSpacing.xs,
                      children: [text, ?trailingColumn],
                    )
                  : text,
            ),
            if (!stacked && trailingColumn != null) trailingColumn,
          ],
        ),
      ),
    );
  }
}
