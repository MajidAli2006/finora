import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  const gbp = Currency.gbp;
  Money gbpOf(int minor) => Money(minorUnits: minor, currency: gbp);

  group('Money arithmetic', () {
    test('adds and subtracts amounts in the same currency exactly', () {
      expect(gbpOf(10) + gbpOf(20), gbpOf(30));
      expect(gbpOf(10) - gbpOf(30), gbpOf(-20));
    });

    test('0.10 + 0.20 equals 0.30 (no floating point drift)', () {
      final sum = Money.fromMajor(0.10, gbp) + Money.fromMajor(0.20, gbp);
      expect(sum, Money.fromMajor(0.30, gbp));
    });

    test('refuses to combine different currencies', () {
      const usd = Money(minorUnits: 100, currency: Currency.usd);
      expect(() => gbpOf(100) + usd, throwsA(isA<CurrencyMismatchException>()));
      expect(
        () => gbpOf(100).compareTo(usd),
        throwsA(isA<CurrencyMismatchException>()),
      );
    });

    test('multiplication rounds half away from zero', () {
      expect(gbpOf(5) * 0.5, gbpOf(3)); // 2.5 -> 3
      expect(gbpOf(-5) * 0.5, gbpOf(-3)); // -2.5 -> -3
      expect(gbpOf(7) * 0.5, gbpOf(4)); // 3.5 -> 4
      expect(gbpOf(10) * 0.333, gbpOf(3)); // 3.33 -> 3
    });

    test('negation and abs', () {
      expect(-gbpOf(5), gbpOf(-5));
      expect(gbpOf(-5).abs, gbpOf(5));
      expect(gbpOf(5).abs, gbpOf(5));
    });
  });

  group('Money.allocate', () {
    test('shares sum exactly to the original with remainder spread first', () {
      final shares = gbpOf(100).allocate(3);
      expect(shares.map((m) => m.minorUnits), [34, 33, 33]);
      expect(shares.sum(gbp), gbpOf(100));
    });

    test('handles negative amounts symmetrically', () {
      final shares = gbpOf(-100).allocate(3);
      expect(shares.map((m) => m.minorUnits), [-34, -33, -33]);
      expect(shares.sum(gbp), gbpOf(-100));
    });

    test('rejects a non-positive part count', () {
      expect(() => gbpOf(1).allocate(0), throwsArgumentError);
    });
  });

  group('Money.ratioOf', () {
    test('returns the fraction of the total', () {
      expect(gbpOf(25).ratioOf(gbpOf(100)), 0.25);
    });

    test('returns 0 for a zero total instead of dividing by zero', () {
      expect(gbpOf(25).ratioOf(gbpOf(0)), 0);
    });
  });

  group('Money.tryParse', () {
    test('parses whole, decimal, negative and grouped input', () {
      expect(Money.tryParse('12', gbp), gbpOf(1200));
      expect(Money.tryParse('12.5', gbp), gbpOf(1250));
      expect(Money.tryParse('-12.05', gbp), gbpOf(-1205));
      expect(Money.tryParse('1,234.56', gbp), gbpOf(123456));
      expect(Money.tryParse('£42', gbp), gbpOf(4200));
    });

    test('ignores the currency symbol, grouping and whitespace', () {
      expect(Money.tryParse('£1,234.56', gbp), gbpOf(123456));
      expect(Money.tryParse(' £ 1,234.56 ', gbp), gbpOf(123456));
      expect(Money.tryParse('1 234.56', gbp), gbpOf(123456));
    });

    test('strips a symbol made of regex-special characters', () {
      // The AED symbol contains a full stop, which must be removed as text
      // rather than treated as a pattern.
      const aed = Currency.aed;
      final symbol = aed.symbol;
      expect(
        Money.tryParse('${symbol}1,500.25', aed),
        const Money(minorUnits: 150025, currency: aed),
      );
      expect(
        Money.tryParse('1,500.25 $symbol', aed),
        const Money(minorUnits: 150025, currency: aed),
      );
    });

    test('parses a plain negative amount', () {
      expect(Money.tryParse('-250', gbp), gbpOf(-25000));
      expect(Money.tryParse('-£250.10', gbp), gbpOf(-25010));
    });

    test('rejects more decimals than the currency allows', () {
      expect(Money.tryParse('1.234', gbp), isNull);
      expect(Money.tryParse('1.5', Currency.jpy), isNull);
    });

    test('rejects malformed input', () {
      expect(Money.tryParse('', gbp), isNull);
      expect(Money.tryParse('abc', gbp), isNull);
      expect(Money.tryParse('1.2.3', gbp), isNull);
    });
  });

  group('Money comparison and equality', () {
    test('orders by minor units', () {
      expect(gbpOf(1) < gbpOf(2), isTrue);
      expect(gbpOf(2) >= gbpOf(2), isTrue);
      expect([gbpOf(3), gbpOf(1), gbpOf(2)]..sort(), [
        gbpOf(1),
        gbpOf(2),
        gbpOf(3),
      ]);
    });

    test('equal amounts share a hash code', () {
      expect(gbpOf(5).hashCode, gbpOf(5).hashCode);
      expect(
        gbpOf(5),
        isNot(const Money(minorUnits: 5, currency: Currency.usd)),
      );
    });
  });

  group('MoneyIterable.sum', () {
    test('sums an empty iterable to zero in the given currency', () {
      expect(<Money>[].sum(gbp), const Money.zero(gbp));
    });
  });
}
