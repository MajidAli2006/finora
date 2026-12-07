import 'dart:async';

import 'dart:ui' as ui;

import 'package:finora_design_system/src/foundation/motion_preferences.dart';
import 'package:finora_design_system/src/organisms/charts/chart_data.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Smooth area line chart that draws itself in and lets the user scrub along
/// it. The scrubbed point is reported through [onPointFocused] so the parent
/// can show its label; the chart only shows the marker.
final class LineChart extends StatefulWidget {
  const LineChart({
    required this.points,
    super.key,
    this.height = 160,
    this.color,
    this.showArea = true,
    this.onPointFocused,
    this.semanticLabel,
  });

  final List<ChartPoint> points;
  final double height;
  final Color? color;
  final bool showArea;
  final ValueChanged<ChartPoint?>? onPointFocused;
  final String? semanticLabel;

  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: FinoraMotion.emphasis,
  );
  late final Animation<double> _draw = CurvedAnimation(
    parent: _controller,
    curve: FinoraMotion.emphasised,
  );
  int? _focused;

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
  void didUpdateWidget(LineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.points, widget.points)) {
      _focused = null;
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrub(Offset local) {
    if (widget.points.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final x = (local.dx / box.size.width).clamp(0.0, 1.0);
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < widget.points.length; i++) {
      final d = (widget.points[i].x - x).abs();
      if (d < bestDistance) {
        bestDistance = d;
        best = i;
      }
    }
    if (best != _focused) {
      setState(() => _focused = best);
      widget.onPointFocused?.call(widget.points[best]);
    }
  }

  void _release() {
    if (_focused == null) return;
    setState(() => _focused = null);
    widget.onPointFocused?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final color = widget.color ?? colors.accent;
    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Report the touch-down position so the first scrub lands where the
        // finger is, not where the drag slop was exceeded.
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: (d) => _scrub(d.localPosition),
        onHorizontalDragUpdate: (d) => _scrub(d.localPosition),
        onHorizontalDragEnd: (_) => _release(),
        onTapDown: (d) => _scrub(d.localPosition),
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _draw,
            builder: (context, _) => CustomPaint(
              painter: _LinePainter(
                points: widget.points,
                progress: _draw.value,
                color: color,
                gridColor: colors.border,
                markerFill: colors.surface,
                showArea: widget.showArea,
                focusedIndex: _focused,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.points,
    required this.progress,
    required this.color,
    required this.gridColor,
    required this.markerFill,
    required this.showArea,
    required this.focusedIndex,
  });

  final List<ChartPoint> points;
  final double progress;
  final Color color;
  final Color gridColor;
  final Color markerFill;
  final bool showArea;
  final int? focusedIndex;

  static const double _padding = FinoraSpacing.sm;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);
    if (points.length < 2) return;

    final minY = points.map((p) => p.y).reduce((a, b) => a < b ? a : b);
    final maxY = points.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    final span = (maxY - minY).abs() < 1e-9 ? 1.0 : maxY - minY;
    final plot = Rect.fromLTWH(
      0,
      _padding,
      size.width,
      size.height - _padding * 2,
    );

    Offset toOffset(ChartPoint p) => Offset(
      plot.left + p.x * plot.width,
      plot.bottom - (p.y - minY) / span * plot.height,
    );

    final offsets = points.map(toOffset).toList(growable: false);
    final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (var i = 1; i < offsets.length; i++) {
      final previous = offsets[i - 1];
      final current = offsets[i];
      final controlX = (previous.dx + current.dx) / 2;
      path.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    // Reveal left to right by clipping to the animated width.
    final revealWidth = size.width * progress;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, revealWidth, size.height));

    if (showArea) {
      final area = Path.from(path)
        ..lineTo(offsets.last.dx, plot.bottom + _padding)
        ..lineTo(offsets.first.dx, plot.bottom + _padding)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, plot.top),
            Offset(0, plot.bottom + _padding),
            [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
          ),
      );
    }

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();

    final focused = focusedIndex;
    if (focused != null && focused < offsets.length) {
      final point = offsets[focused];
      canvas
        ..drawLine(
          Offset(point.dx, 0),
          Offset(point.dx, size.height),
          Paint()
            ..color = color.withValues(alpha: 0.4)
            ..strokeWidth = 1,
        )
        ..drawCircle(point, 7, Paint()..color = markerFill)
        ..drawCircle(
          point,
          7,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
    } else if (progress >= 1) {
      final last = offsets.last;
      canvas
        ..drawCircle(last, 5, Paint()..color = markerFill)
        ..drawCircle(
          last,
          5,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
    }
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = _padding + (size.height - _padding * 2) * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.focusedIndex != focusedIndex ||
      oldDelegate.color != color ||
      !listEquals(oldDelegate.points, points);
}
