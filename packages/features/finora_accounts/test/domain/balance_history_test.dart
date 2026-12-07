import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  // Monday 15 June 2026 at noon; a three-day window covers 12, 13 and 14 June
  // plus today, because DateRange.lastDays ends at "now".
  final now = clock.now();

  BalanceMovement movement(DateTime date, int minor) =>
      BalanceMovement(date: date, amount: gbp(minor));

  group('BalanceHistory.reconstruct', () {
    test('walks backwards from the current balance one day at a time', () {
      final range = DateRange(start: DateTime(2026, 6, 12), end: now);
      final points = BalanceHistory.reconstruct(
        currentBalance: gbp(10000),
        movements: [
          movement(DateTime(2026, 6, 15, 9), -2000), // today
          movement(DateTime(2026, 6, 14, 18), 5000), // yesterday
          movement(DateTime(2026, 6, 12, 8), -1000), // first day
        ],
        range: range,
      );

      expect(points.map((p) => p.day), [
        DateTime(2026, 6, 12),
        DateTime(2026, 6, 13),
        DateTime(2026, 6, 14),
        DateTime(2026, 6, 15),
      ]);
      expect(points.map((p) => p.balance.minorUnits), [
        // End of 12 June: current minus everything after it (-2000 + 5000).
        7000,
        7000,
        // End of 14 June: current minus today's -2000.
        12000,
        10000,
      ]);
    });

    test('subtracts movements dated after the range', () {
      final range = DateRange(
        start: DateTime(2026, 6, 13),
        end: DateTime(2026, 6, 14),
      );
      final points = BalanceHistory.reconstruct(
        currentBalance: gbp(1000),
        movements: [movement(DateTime(2026, 6, 20), 400)],
        range: range,
      );

      expect(points.single.balance, gbp(600));
    });

    test('ignores movements before the range and the order given', () {
      final range = DateRange(start: DateTime(2026, 6, 14), end: now);
      final points = BalanceHistory.reconstruct(
        currentBalance: gbp(1000),
        movements: [
          movement(DateTime(2026, 6, 2), -99999),
          movement(DateTime(2026, 6, 15, 8), 100),
          movement(DateTime(2026, 6, 14, 8), 50),
        ],
        range: range,
      );

      expect(points.map((p) => p.balance.minorUnits), [900, 1000]);
    });

    test('is flat with no movements', () {
      final range = DateRange(start: DateTime(2026, 6, 13), end: now);
      final points = BalanceHistory.reconstruct(
        currentBalance: gbp(777),
        movements: const <BalanceMovement>[],
        range: range,
      );

      expect(points.length, 3);
      expect(points.every((p) => p.balance == gbp(777)), isTrue);
    });
  });
}
