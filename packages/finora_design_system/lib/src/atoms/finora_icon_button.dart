import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Icon button with a 44pt hit target and a required accessible label.
final class FinoraIconButton extends StatelessWidget {
  const FinoraIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
    this.filled = false,
    this.badge = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool filled;

  /// Shows a small dot (unread notifications).
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Tooltip(
      message: semanticLabel,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: onPressed,
            icon: Icon(icon),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            style: IconButton.styleFrom(
              foregroundColor: colors.textPrimary,
              backgroundColor: filled ? colors.surface : null,
              shape: filled
                  ? CircleBorder(side: BorderSide(color: colors.border))
                  : const CircleBorder(),
            ),
          ),
          if (badge)
            Positioned(
              top: 8,
              right: 8,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.expense,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 1.5),
                  ),
                  child: const SizedBox.square(dimension: 10),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
