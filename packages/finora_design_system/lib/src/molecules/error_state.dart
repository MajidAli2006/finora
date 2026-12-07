import 'package:finora_design_system/src/atoms/finora_button.dart';
import 'package:finora_design_system/src/motion/fade_slide_in.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Failure placeholder with retry. [message] is the user-facing text the
/// feature derived from its failure; this widget never maps errors itself.
final class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.message,
    super.key,
    this.title,
    this.onRetry,
    this.icon = Icons.cloud_off_rounded,
    this.compact = false,
  });

  final String message;
  final String? title;
  final VoidCallback? onRetry;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = context.dsL10n;
    return FadeSlideIn(
      child: Semantics(
        liveRegion: true,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(
              compact ? FinoraSpacing.lg : FinoraSpacing.xxxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: FinoraSpacing.md,
              children: [
                Icon(icon, size: compact ? 28 : 40, color: colors.expense),
                Text(
                  title ?? l10n.somethingWentWrong,
                  style: context.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  message,
                  style: context.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                if (onRetry != null)
                  FinoraButton.secondary(
                    label: l10n.retry,
                    onPressed: onRetry,
                    icon: Icons.refresh_rounded,
                    size: FinoraButtonSize.small,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
