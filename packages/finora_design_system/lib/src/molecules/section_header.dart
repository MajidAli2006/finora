import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Title row with an optional trailing action ("See all").
final class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    super.key,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: FinoraSpacing.md),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Padding(
      padding: padding,
      child: Row(
        spacing: FinoraSpacing.sm,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.textTheme.titleLarge),
            ),
          ),
          if (actionLabel != null)
            TextButton.icon(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: colors.accent,
                backgroundColor: colors.accentSoft,
                minimumSize: const Size(44, 36),
                padding: const EdgeInsetsDirectional.only(
                  start: FinoraSpacing.md,
                  end: FinoraSpacing.sm,
                ),
                visualDensity: VisualDensity.compact,
                textStyle: context.textTheme.labelMedium,
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
              label: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}
