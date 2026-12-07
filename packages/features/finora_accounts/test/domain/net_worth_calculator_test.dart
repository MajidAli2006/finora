import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('NetWorthCalculator.summarise', () {
    test(
      'splits positive balances into assets and negative into liabilities',
      () {
        final summary = NetWorthCalculator.summarise([
          account(id: 'a'),
          account(id: 'b', type: AccountType.savings, balanceMinor: 1462884),
          account(id: 'c', type: AccountType.credit, balanceMinor: -99791),
        ], currency: Currency.gbp);

        expect(summary.assets, gbp(1704582));
        expect(summary.liabilities, gbp(99791));
        expect(summary.total, gbp(1604791));
      },
    );

    test('treats an overdrawn current account as a liability', () {
      final summary = NetWorthCalculator.summarise([
        account(id: 'a', balanceMinor: -5000),
      ], currency: Currency.gbp);

      expect(summary.assets, gbp(0));
      expect(summary.liabilities, gbp(5000));
      expect(summary.total, gbp(-5000));
    });

    test('ignores accounts held in another currency instead of converting', () {
      final usd = Account(
        id: 'usd',
        name: 'US Dollars',
        type: AccountType.savings,
        institution: 'Wise',
        maskedNumber: '0001',
        balance: const Money(minorUnits: 100000, currency: Currency.usd),
        openingBalance: const Money(minorUnits: 0, currency: Currency.usd),
        colorIndex: 2,
        lastUpdated: clock.now(),
      );
      final summary = NetWorthCalculator.summarise([
        account(id: 'a', balanceMinor: 1000),
        usd,
      ], currency: Currency.gbp);

      expect(summary.total, gbp(1000));
    });

    test('is zero for no accounts', () {
      expect(
        NetWorthCalculator.summarise(const [], currency: Currency.gbp),
        NetWorthSummary.empty(Currency.gbp),
      );
    });
  });
}
