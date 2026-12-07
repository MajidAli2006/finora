import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ChartSegment has value equality and matching hashCodes', () {
    const a = ChartSegment(label: 'Food', value: 10, formattedValue: '£10');
    const b = ChartSegment(label: 'Food', value: 10, formattedValue: '£10');
    const different = ChartSegment(
      label: 'Food',
      value: 11,
      formattedValue: '£11',
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(different));
  });

  test('ChartPoint has value equality and matching hashCodes', () {
    const a = ChartPoint(x: 0.5, y: 0.2, label: '12 Mar');
    const b = ChartPoint(x: 0.5, y: 0.2, label: '12 Mar');
    const different = ChartPoint(x: 0.5, y: 0.3, label: '12 Mar');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(different));
  });
}
