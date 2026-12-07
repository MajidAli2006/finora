import 'package:finora_core/finora_core.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final june = DateRange.month(clock.now());

  SpendingSummary analyse(Iterable<Transaction> items, {DateRange? range}) =>
      SpendingAnalyzer.analyse(
        items,
        range: range ?? june,
        currency: Currency.gbp,
      );

  group('SpendingAnalyzer', () {
    test(
      'sums expenses and income, ignoring transfers and other currencies',
      () {
        final summary = analyse(juneTransactions);
        expect(summary.totalSpent, gbp(12500));
        expect(summary.totalIncome, gbp(300000));
        expect(summary.transactionCount, 4);
        expect(summary.net, gbp(287500));
      },
    );

    test('excludes transactions outside the range', () {
      final summary = analyse([
        ...juneTransactions,
        transaction(id: 'old', amountMinor: -10000, daysAgo: 40),
      ]);
      expect(summary.totalSpent, gbp(12500));
    });

    test('groups by category, largest first, with shares summing to one', () {
      final summary = analyse(juneTransactions);
      expect(summary.byCategory.map((c) => c.category), [
        TransactionCategory.groceries,
        TransactionCategory.dining,
      ]);
      expect(summary.byCategory.first.total, gbp(10000));
      expect(summary.byCategory.first.share, 0.8);
      expect(
        summary.byCategory.fold<double>(0, (sum, c) => sum + c.share),
        closeTo(1, 1e-9),
      );
    });

    test('ranks merchants by total with payment counts, capped at five', () {
      final many = [
        for (var i = 0; i < 8; i++)
          transaction(
            id: 'm$i',
            amountMinor: -100 * (i + 1),
            daysAgo: 1,
            merchant: 'Shop $i',
          ),
        ...juneTransactions,
      ];
      final summary = analyse(many);
      expect(summary.topMerchants, hasLength(5));
      expect(summary.topMerchants.first.merchant, 'Tesco');
      expect(summary.topMerchants.first.count, 2);
      expect(summary.topMerchants.first.total, gbp(10000));
    });

    test(
      'produces one zero-filled entry per day of the range, oldest first',
      () {
        final summary = analyse(juneTransactions);
        expect(summary.dailySpend, hasLength(30));
        expect(summary.dailySpend.first.day, DateTime(2026, 6));
        expect(summary.dailySpend.last.day, DateTime(2026, 6, 30));
        final june14 = summary.dailySpend[13];
        expect(june14.total, gbp(10000));
        expect(summary.dailySpend[0].total, const Money.zero(Currency.gbp));
      },
    );

    test('average per day spreads spending across every day in the range', () {
      final summary = analyse(juneTransactions);
      // 12500 / 30 days = 416.67 → rounds to 417 minor units.
      expect(summary.averagePerDay, gbp(417));
    });

    test('savings rate is null without income', () {
      final summary = analyse([
        transaction(id: 'x', amountMinor: -500, daysAgo: 1),
      ]);
      expect(summary.savingsRate, isNull);
      expect(analyse(juneTransactions).savingsRate, closeTo(0.9583, 1e-4));
    });

    test('an empty window is explicitly empty', () {
      final summary = analyse(const []);
      expect(summary.isEmpty, isTrue);
      expect(summary.averagePerDay, const Money.zero(Currency.gbp));
    });
  });

  group('SpendingPeriod', () {
    test('previous range is aligned to whole months', () {
      final now = clock.now();
      expect(
        SpendingPeriod.thisMonth.previousRange(now: now),
        DateRange(start: DateTime(2026, 5), end: DateTime(2026, 6)),
      );
      expect(
        SpendingPeriod.lastThreeMonths.previousRange(now: now),
        DateRange(start: DateTime(2026), end: DateTime(2026, 4)),
      );
    });

    test('resolves ranges relative to now', () {
      final now = clock.now();
      expect(SpendingPeriod.thisMonth.range(now: now), DateRange.month(now));
      expect(
        SpendingPeriod.lastMonth.range(now: now),
        DateRange(start: DateTime(2026, 5), end: DateTime(2026, 6)),
      );
      expect(
        SpendingPeriod.lastThreeMonths.range(now: now),
        DateRange(start: DateTime(2026, 4), end: DateTime(2026, 7)),
      );
    });
  });

  group('SpendingForecaster', () {
    test('extrapolates the current month from the elapsed pace', () {
      final summary = analyse(juneTransactions);
      // 12500 spent in 15 of 30 days → 25000 by month end.
      expect(
        SpendingForecaster.forecastMonthEnd(summary, now: clock.now()),
        gbp(25000),
      );
    });

    test('is null for a closed month or too early in the month', () {
      final may = analyse(const [], range: DateRange.month(DateTime(2026, 5)));
      expect(
        SpendingForecaster.forecastMonthEnd(may, now: clock.now()),
        isNull,
      );
      final summary = analyse(juneTransactions);
      expect(
        SpendingForecaster.forecastMonthEnd(summary, now: DateTime(2026, 6, 2)),
        isNull,
      );
    });

    test('returns the actual total on the last day of the month', () {
      final summary = analyse(juneTransactions);
      expect(
        SpendingForecaster.forecastMonthEnd(
          summary,
          now: DateTime(2026, 6, 30),
        ),
        summary.totalSpent,
      );
    });
  });
}
