import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps widths onto size classes at the documented boundaries', () {
    expect(WindowSizeClass.fromWidth(0), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(599), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(999), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(1000), WindowSizeClass.expanded);
  });

  test('layout derives gutter and columns from the size class', () {
    const compact = FinoraLayout(
      sizeClass: WindowSizeClass.compact,
      width: 390,
    );
    const expanded = FinoraLayout(
      sizeClass: WindowSizeClass.expanded,
      width: 1280,
    );
    expect(compact.gutter, FinoraSpacing.gutterCompact);
    expect(compact.columns, 1);
    expect(expanded.gutter, FinoraSpacing.gutterExpanded);
    expect(expanded.columns, 3);
  });
}
