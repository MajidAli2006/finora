import 'package:finora_design_system/src/atoms/finora_button.dart';
import 'package:finora_design_system/src/motion/fade_slide_in.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Friendly empty placeholder with an optional call to action.
final class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    super.key,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return FadeSlideIn(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(FinoraSpacing.xxxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: FinoraSpacing.md,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.accent.withValues(alpha: 0.18),
                      colors.accent.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: const BorderRadius.all(Radius.circular(28)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(FinoraSpacing.xxl),
                  child: Icon(icon, size: 36, color: colors.accent),
                ),
              ),
              Text(
                title ?? context.dsL10n.nothingHere,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (message != null)
                Text(
                  message!,
                  style: context.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              if (actionLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: FinoraSpacing.sm),
                  child: FinoraButton.tonal(
                    label: actionLabel!,
                    onPressed: onAction,
                    size: FinoraButtonSize.small,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
