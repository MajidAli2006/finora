import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Text input with label, helper/error text and an accessible reveal toggle
/// for secrets. Error text animates in so validation never jolts the form.
///
/// The visible label is also the field's accessible name, and an error is a
/// live region, so a screen reader hears the field announced by name and
/// hears validation the moment it appears.
final class FinoraTextField extends StatefulWidget {
  const FinoraTextField({
    required this.label,
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.helper,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.style,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helper;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool autofocus;
  final TextAlign textAlign;
  final TextStyle? style;

  @override
  State<FinoraTextField> createState() => _FinoraTextFieldState();
}

class _FinoraTextFieldState extends State<FinoraTextField> {
  late bool _obscured = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = context.dsL10n;
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: FinoraSpacing.sm,
      children: [
        Text(
          widget.label,
          style: context.textTheme.labelLarge?.copyWith(
            color: hasError ? colors.expense : colors.textSecondary,
          ),
        ),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            obscureText: _obscured,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            textAlign: widget.textAlign,
            style: widget.style ?? context.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Icon(widget.prefixIcon, size: 20),
              suffixIcon: widget.obscure
                  ? IconButton(
                      onPressed: () => setState(() => _obscured = !_obscured),
                      tooltip: _obscured
                          ? l10n.showPassword
                          : l10n.hidePassword,
                      icon: Icon(
                        _obscured
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                    )
                  : widget.suffix,
              // Error text is rendered below so it can animate.
              enabledBorder: hasError
                  ? context.theme.inputDecorationTheme.errorBorder
                  : null,
              focusedBorder: hasError
                  ? context.theme.inputDecorationTheme.focusedErrorBorder
                  : null,
            ),
          ),
        ),
        AnimatedSize(
          duration: FinoraMotion.fast,
          curve: FinoraMotion.standard,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: FinoraMotion.fast,
            child: switch ((widget.errorText, widget.helper)) {
              (final error?, _) => Semantics(
                key: ValueKey('error:$error'),
                liveRegion: true,
                child: Text(
                  error,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.expense,
                  ),
                ),
              ),
              (null, final helper?) => Text(
                helper,
                key: ValueKey('helper:$helper'),
                style: context.textTheme.bodySmall,
              ),
              _ => const SizedBox.shrink(key: ValueKey('none')),
            },
          ),
        ),
      ],
    );
  }
}
