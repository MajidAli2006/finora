import 'package:finora_accounts/finora_accounts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  group('AccountType', () {
    test('round-trips through its wire key', () {
      for (final type in AccountType.values) {
        expect(AccountType.fromKey(type.key), type);
      }
    });

    test('rejects unknown keys loudly rather than guessing', () {
      expect(() => AccountType.fromKey('crypto'), throwsFormatException);
    });

    test('only credit is a liability', () {
      expect(
        AccountType.values.where((t) => t.isLiability),
        [AccountType.credit],
      );
    });
  });

  group('Account', () {
    test('reports change since opening in the account currency', () {
      final a = account();
      expect(a.changeSinceOpening, gbp(-213302));
      expect(a.isLiability, isFalse);
    });
  });
}
