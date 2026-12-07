import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/foundation/text_scale.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

final class SegmentOption<T> {
  const SegmentOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Pill selector with a sliding indicator (period pickers, filters). Keyboard
/// and screen-reader users get radio semantics per segment. The control is
/// as tall as its longest label, so wrapped labels never clip, and once text
/// is large the segments stack vertically so no label breaks mid-word.
final class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  }) : assert(options.length >= 2, 'Need at least two segments');

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final index = options.indexWhere((o) => o.value == selected);
    final stacked = FinoraTextScale.of(context).isLarge;
    final position = index <= 0 ? -1.0 : -1 + 2 * index / (options.length - 1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: FinoraRadii.chip,
      ),
      child: Padding(
        padding: const EdgeInsets.all(FinoraSpacing.xs),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: MotionPreferences.resolve(
                  context,
                  FinoraMotion.medium,
                ),
                curve: FinoraMotion.standard,
                alignment: stacked
                    ? AlignmentDirectional(0, position)
                    : AlignmentDirectional(position, 0),
                child: FractionallySizedBox(
                  widthFactor: stacked ? 1 : 1 / options.length,
                  heightFactor: stacked ? 1 / options.length : 1,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        borderRadius: FinoraRadii.chip,
                        boxShadow: [
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (stacked)
              IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in options)
                      Expanded(
                        child: _Segment(
                          option: option,
                          selected: option.value == selected,
                          onTap: () => onChanged(option.value),
                        ),
                      ),
                  ],
                ),
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in options)
                      Expanded(
                        child: _Segment(
                          option: option,
                          selected: option.value == selected,
                          onTap: () => onChanged(option.value),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final SegmentOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final color = selected ? colors.textPrimary : colors.textMuted;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: option.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: FinoraRadii.chip,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FinoraSpacing.sm,
            vertical: FinoraSpacing.sm + FinoraSpacing.xxs,
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: FinoraMotion.fast,
              style: context.textTheme.labelMedium!.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: FinoraSpacing.xs,
                children: [
                  if (option.icon != null)
                    Icon(option.icon, size: 16, color: color),
                  Flexible(child: Text(option.label)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
