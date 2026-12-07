import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

enum FeedbackTone { neutral, success, error }

/// Floating snack bar with a tone icon. Replaces any visible one so a burst
/// of events never queues a backlog of messages.
abstract final class FinoraFeedback {
  static void show(
    BuildContext context,
    String message, {
    FeedbackTone tone = FeedbackTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = context.finoraColors;
    final (IconData icon, Color color) = switch (tone) {
      FeedbackTone.neutral => (Icons.info_outline_rounded, colors.info),
      FeedbackTone.success => (
        Icons.check_circle_outline_rounded,
        colors.income,
      ),
      FeedbackTone.error => (Icons.error_outline_rounded, colors.expense),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            spacing: FinoraSpacing.md,
            children: [
              Icon(icon, color: color, size: 20),
              Expanded(child: Text(message)),
            ],
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }
}
