import 'package:flutter/foundation.dart';

/// One slice or bar. [value] is unit-less; callers pre-format [formattedValue]
/// so charts never know about currencies.
@immutable
final class ChartSegment {
  const ChartSegment({
    required this.label,
    required this.value,
    required this.formattedValue,
    this.color,
  }) : assert(value >= 0, 'Chart segments cannot be negative');

  final String label;
  final double value;
  final String formattedValue;

  /// Explicit colour; otherwise the series palette by index.
  final int? color;

  @override
  bool operator ==(Object other) =>
      other is ChartSegment &&
      other.label == label &&
      other.value == value &&
      other.formattedValue == formattedValue &&
      other.color == color;

  @override
  int get hashCode => Object.hash(label, value, formattedValue, color);
}

/// A point on a line chart. [x] is a normalised position 0..1 (callers map
/// dates onto it) so the painter needs no calendar knowledge.
@immutable
final class ChartPoint {
  const ChartPoint({required this.x, required this.y, required this.label});

  final double x;
  final double y;

  /// Accessible description, e.g. "12 Mar: £1,240.00".
  final String label;

  @override
  bool operator ==(Object other) =>
      other is ChartPoint &&
      other.x == x &&
      other.y == y &&
      other.label == label;

  @override
  int get hashCode => Object.hash(x, y, label);
}
