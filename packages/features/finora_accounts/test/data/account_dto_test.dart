import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_accounts/src/data/models/account_dto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('AccountDto', () {
    test('anchors fixture freshness to the clock', () {
      final dto = AccountDto.fromFixture(
        fixtureRow(id: 'a', lastUpdatedHoursAgo: 5),
        now: clock.now(),
      );
      expect(dto.lastUpdated, clock.now().subtract(const Duration(hours: 5)));
    });

    test('round-trips through json and the entity', () {
      final original = account(type: AccountType.credit, balanceMinor: -99791);
      final dto = AccountDto.fromEntity(original);
      final restored = AccountDto.fromJson(dto.toJson()).toEntity();
      expect(restored, original);
    });

    test('rejects an unknown currency code rather than coercing it', () {
      final dto = AccountDto.fromJson({
        ...AccountDto.fromEntity(account()).toJson(),
        'currency': 'XYZ',
      });
      expect(dto.toEntity, throwsFormatException);
    });

    test('maps the type key and currency code', () {
      final entity = AccountDto.fromFixture(
        fixtureRow(id: 'a', type: 'investment'),
        now: clock.now(),
      ).toEntity();
      expect(entity.type, AccountType.investment);
      expect(entity.currency.code, 'GBP');
    });
  });
}
