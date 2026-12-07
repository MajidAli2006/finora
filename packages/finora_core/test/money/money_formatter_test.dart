import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  const formatter = MoneyFormatter(locale: 'en_GB');
  Money gbp(int minor) => Money(minorUnits: minor, currency: Currency.gbp);

  test('formats with symbol, grouping and two decimals', () {
    expect(formatter.format(gbp(123456)), '£1,234.56');
  });

  test('formats negative amounts with a leading minus', () {
    expect(formatter.format(gbp(-1200)), '-£12.00');
  });

  test('adds an explicit plus only when asked', () {
    expect(formatter.format(gbp(1200), showSign: true), '+£12.00');
    expect(formatter.format(gbp(1200)), '£12.00');
    expect(formatter.format(gbp(0), showSign: true), '£0.00');
  });

  test('compact form abbreviates thousands and keeps small amounts exact', () {
    expect(formatter.compact(gbp(125000)), '£1.25K');
    expect(formatter.compact(gbp(99999)), '£999.99');
  });

  test('plain form drops the currency symbol', () {
    expect(formatter.plain(gbp(123456)), '1,234.56');
  });

  test('respects zero-decimal currencies', () {
    const jpyFormatter = MoneyFormatter(locale: 'ja_JP');
    const yen = Money(minorUnits: 1500, currency: Currency.jpy);
    expect(jpyFormatter.format(yen), '¥1,500');
  });
}
