import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('fromCode is case-insensitive and null for unknown codes', () {
    expect(Currency.fromCode('gbp'), Currency.gbp);
    expect(Currency.fromCode('USD'), Currency.usd);
    expect(Currency.fromCode('XXX'), isNull);
  });

  test('parse returns the currency for a known code', () {
    expect(Currency.parse('GBP'), Currency.gbp);
    expect(Currency.parse('aed'), Currency.aed);
  });

  test('parse throws for an unknown code rather than falling back', () {
    expect(
      () => Currency.parse('XXX'),
      throwsA(
        isA<FormatException>().having((e) => e.source, 'source', 'XXX'),
      ),
    );
  });

  test('minorUnitsPerMajor follows the minor unit digits', () {
    expect(Currency.gbp.minorUnitsPerMajor, 100);
    expect(Currency.jpy.minorUnitsPerMajor, 1);
  });
}
