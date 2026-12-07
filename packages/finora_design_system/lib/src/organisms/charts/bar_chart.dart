import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/organisms/charts/chart_data.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// Vertical bars that grow in with a stagger. Each bar is a focusable,
/// labelled semantics node, so the chart reads as a list.
final class BarChart extends StatelessWidget {
  const BarChart({
    required this.segments,
    super.key,
    this.height = 140,
    this.highlightIndex,
    this.onBarTap,
    this.color,
  });

  final List<ChartSegment> segments;
  final double height;
  final int? highlightIndex;
  final ValueChanged<int>? onBarTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final l10n = context.dsL10n;
    final max = segments.fold<double>(
      0,
      (m, s) => s.value > m ? s.value : m,
    );
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: FinoraSpacing.sm,
        children: [
          for (final (i, segment) in segments.indexed)
            Expanded(
              child: Semantics(
                label: l10n.chartSeriesSummary(
                  segment.label,
                  segment.formattedValue,
                ),
                button: onBarTap != null,
                selected: highlightIndex == i,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBarTap == null ? null : () => onBarTap!(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: FinoraSpacing.xs,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: max == 0 ? 0 : segment.value / max,
                            ),
                            duration: MotionPreferences.resolve(
                              context,
                              FinoraMotion.emphasis + FinoraMotion.stagger * i,
                            ),
                            curve: FinoraMotion.emphasised,
                            builder: (context, fraction, _) =>
                                FractionallySizedBox(
                                  widthFactor: 1,
                                  heightFactor: fraction.clamp(0.02, 1),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color:
                                          highlightIndex != null &&
                                              highlightIndex != i
                                          ? (color ?? colors.accent).withValues(
                                              alpha: 0.35,
                                            )
                                          : color ?? colors.accent,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(FinoraRadii.xs),
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Text(
                          segment.label,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: highlightIndex == i
                                ? colors.textPrimary
                                : colors.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          softWrap: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
