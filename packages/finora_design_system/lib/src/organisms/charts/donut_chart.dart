import 'dart:async';

import 'dart:math' as math;

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/organisms/charts/chart_data.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Animated donut. Sweeps in on first build, re-animates when data changes,
/// highlights a tapped segment and exposes each segment to screen readers.
final class DonutChart extends StatefulWidget {
  const DonutChart({
    required this.segments,
    super.key,
    this.size = 180,
    this.thickness = 22,
    this.selectedIndex,
    this.onSegmentSelected,
    this.center,
  });

  final List<ChartSegment> segments;
  final double size;
  final double thickness;
  final int? selectedIndex;
  final ValueChanged<int?>? onSegmentSelected;
  final Widget? center;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: FinoraMotion.emphasis,
  );
  late final Animation<double> _sweep = CurvedAnimation(
    parent: _controller,
    curve: FinoraMotion.emphasised,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = MotionPreferences.resolve(
      context,
      FinoraMotion.emphasis,
    );
  }

  @override
  void didUpdateWidget(DonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.segments, widget.segments)) {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details) {
    final onSelected = widget.onSegmentSelected;
    if (onSelected == null) return;
    final center = Offset(widget.size / 2, widget.size / 2);
    final local = details.localPosition - center;
    final radius = local.distance;
    final outer = widget.size / 2;
    if (radius > outer || radius < outer - widget.thickness - 8) {
      onSelected(null);
      return;
    }
    var angle = math.atan2(local.dy, local.dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    final total = _total;
    if (total == 0) return;
    var start = 0.0;
    for (var i = 0; i < widget.segments.length; i++) {
      final extent = widget.segments[i].value / total * math.pi * 2;
      if (angle >= start && angle < start + extent) {
        onSelected(widget.selectedIndex == i ? null : i);
        return;
      }
      start += extent;
    }
  }

  double get _total =>
      widget.segments.fold(0, (sum, segment) => sum + segment.value);

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final total = _total;
    final l10n = context.dsL10n;
    return Semantics(
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _handleTap,
            child: SizedBox.square(
              dimension: widget.size,
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, child) => CustomPaint(
                  painter: _DonutPainter(
                    segments: widget.segments,
                    progress: _sweep.value,
                    thickness: widget.thickness,
                    selectedIndex: widget.selectedIndex,
                    colorFor: (i, segment) => segment.color != null
                        ? Color(segment.color!)
                        : colors.chartColor(i),
                    trackColor: colors.surfaceMuted,
                  ),
                  child: child,
                ),
                child: Center(child: widget.center),
              ),
            ),
          ),
          // Invisible rows give assistive technology one entry per segment.
          for (final (i, segment) in widget.segments.indexed)
            Semantics(
              label: l10n.chartSeriesSummary(
                segment.label,
                '${segment.formattedValue}, '
                '${l10n.percentOfTotal(_percent(segment.value, total))}',
              ),
              selected: widget.selectedIndex == i,
              child: const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }

  static String _percent(double value, double total) =>
      total == 0 ? '0' : (value / total * 100).round().toString();
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.progress,
    required this.thickness,
    required this.selectedIndex,
    required this.colorFor,
    required this.trackColor,
  });

  final List<ChartSegment> segments;
  final double progress;
  final double thickness;
  final int? selectedIndex;
  final Color Function(int index, ChartSegment segment) colorFor;
  final Color trackColor;

  static const _gap = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(thickness / 2 + 4);
    final total = segments.fold<double>(0, (sum, s) => sum + s.value);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (total == 0) return;

    var start = -math.pi / 2;
    final totalSweep = math.pi * 2 * progress;
    var drawn = 0.0;
    for (var i = 0; i < segments.length; i++) {
      final extent = segments[i].value / total * math.pi * 2;
      final remaining = totalSweep - drawn;
      if (remaining <= 0) break;
      final visible = math.min(extent, remaining);
      final selected = selectedIndex == i;
      final dim = selectedIndex != null && !selected;
      final paint = Paint()
        ..color = colorFor(i, segments[i]).withValues(alpha: dim ? 0.35 : 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? thickness + 6 : thickness
        ..strokeCap = StrokeCap.butt;
      final gap = segments.length > 1 ? _gap : 0.0;
      if (visible - gap > 0) {
        canvas.drawArc(
          selected ? rect.inflate(3) : rect,
          start + gap / 2,
          visible - gap,
          false,
          paint,
        );
      }
      start += extent;
      drawn += extent;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.selectedIndex != selectedIndex ||
      !listEquals(oldDelegate.segments, segments) ||
      oldDelegate.trackColor != trackColor;
}
