import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Settings row with a switch. The whole row toggles, and the switch is the
/// semantic control so screen readers announce one element.
final class FinoraSwitchTile extends StatelessWidget {
  const FinoraSwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FinoraSpacing.lg,
            vertical: FinoraSpacing.md,
          ),
          child: Row(
            spacing: FinoraSpacing.md,
            children: [
              if (icon != null) Icon(icon, color: colors.textSecondary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: FinoraSpacing.xxs,
                  children: [
                    Text(title, style: context.textTheme.bodyLarge),
                    if (subtitle != null)
                      Text(subtitle!, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              Switch.adaptive(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
