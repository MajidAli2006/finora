import 'package:finora_app/src/navigation/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRoutes', () {
    test('only the welcome, sign-in and register paths are public', () {
      expect(AppRoutes.isPublic(AppRoutes.welcome), isTrue);
      expect(AppRoutes.isPublic(AppRoutes.signIn), isTrue);
      expect(AppRoutes.isPublic(AppRoutes.register), isTrue);
      expect(AppRoutes.isPublic(AppRoutes.home), isFalse);
      expect(AppRoutes.isPublic(AppRoutes.accounts), isFalse);
      expect(AppRoutes.isPublic(AppRoutes.splash), isFalse);
    });

    test('a public prefix only matches whole path segments', () {
      expect(AppRoutes.isPublic('/sign-in/help'), isTrue);
      expect(AppRoutes.isPublic('/sign-inner'), isFalse);
    });

    test('detail paths nest under their owning section', () {
      expect(AppRoutes.transaction('t1'), '/home/transactions/t1');
      expect(AppRoutes.account('a1'), '/accounts/a1');
      expect(AppRoutes.accountTransactions('a1'), '/accounts/a1/transactions');
      expect(AppRoutes.goal('g1'), '/goals/g1');
      expect(AppRoutes.homeFeatureFlags, startsWith(AppRoutes.homeSettings));
    });
  });
}
