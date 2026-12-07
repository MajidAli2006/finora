import 'package:finora_design_system/src/motion/press_scale.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_shadows.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

enum FinoraButtonVariant { primary, secondary, tonal, ghost, danger }

enum FinoraButtonSize { regular, small }

/// The one button. Variants cover hierarchy; [loading] swaps the label for a
/// spinner and blocks taps without changing size, so layouts never jump.
///
/// Buttons are pills. The primary variant paints the brand gradient and
/// casts a coloured glow so the main action is unmistakable.
final class FinoraButton extends StatelessWidget {
  const FinoraButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = FinoraButtonVariant.primary,
    this.size = FinoraButtonSize.regular,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  const FinoraButton.primary({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = FinoraButtonSize.regular,
  }) : variant = FinoraButtonVariant.primary;

  const FinoraButton.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = FinoraButtonSize.regular,
  }) : variant = FinoraButtonVariant.secondary;

  const FinoraButton.tonal({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = FinoraButtonSize.regular,
  }) : variant = FinoraButtonVariant.tonal;

  const FinoraButton.ghost({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = FinoraButtonSize.regular,
  }) : variant = FinoraButtonVariant.ghost;

  const FinoraButton.danger({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = FinoraButtonSize.regular,
  }) : variant = FinoraButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final FinoraButtonVariant variant;
  final FinoraButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final scheme = context.colorScheme;
    final height = size == FinoraButtonSize.regular ? 52.0 : 40.0;
    final textStyle =
        (size == FinoraButtonSize.regular
                ? context.textTheme.labelLarge
                : context.textTheme.labelMedium)
            ?.copyWith(fontWeight: FontWeight.w600);

    final (
      Color background,
      Color foreground,
      BorderSide? side,
    ) = switch (variant) {
      FinoraButtonVariant.primary => (
        colors.accent,
        scheme.onPrimary,
        null,
      ),
      FinoraButtonVariant.secondary => (
        colors.surface,
        colors.textPrimary,
        BorderSide(color: colors.border, width: 1.2),
      ),
      FinoraButtonVariant.tonal => (colors.accentSoft, colors.accent, null),
      FinoraButtonVariant.ghost => (
        Colors.transparent,
        colors.accent,
        null,
      ),
      FinoraButtonVariant.danger => (
        colors.expenseSoft,
        colors.expense,
        null,
      ),
    };

    final gradient = variant == FinoraButtonVariant.primary && _enabled;
    final style = ButtonStyle(
      // A minimum rather than a fixed height: at large text sizes the label
      // wraps onto more lines and the pill grows with it.
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: size == FinoraButtonSize.regular
              ? FinoraSpacing.xl
              : FinoraSpacing.lg,
          vertical: FinoraSpacing.sm,
        ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      side: WidgetStatePropertyAll(side),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      textStyle: WidgetStatePropertyAll(textStyle),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? colors.surfaceMuted
            : gradient
            ? Colors.transparent
            : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? colors.textMuted
            : foreground,
      ),
      overlayColor: WidgetStatePropertyAll(
        foreground.withValues(alpha: 0.08),
      ),
      animationDuration: FinoraMotion.fast,
    );

    final content = AnimatedSwitcher(
      duration: FinoraMotion.fast,
      switchInCurve: FinoraMotion.enter,
      switchOutCurve: FinoraMotion.exit,
      child: loading
          ? SizedBox.square(
              key: const ValueKey('loading'),
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: foreground,
              ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              spacing: FinoraSpacing.sm,
              children: [
                if (icon != null) Icon(icon, size: 20),
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );

    Widget button = FilledButton(
      style: style,
      onPressed: _enabled ? onPressed : null,
      child: content,
    );
    if (gradient) {
      button = DecoratedBox(
        decoration: BoxDecoration(
          gradient: colors.brandGradient,
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          boxShadow: FinoraShadows.glow(colors.accent),
        ),
        child: button,
      );
    }
    button = Semantics(
      button: true,
      enabled: _enabled,
      label: loading ? '$label, ${context.dsL10n.loading}' : null,
      child: PressScale(enabled: _enabled, child: button),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
