import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_accounts/src/data/repositories/local_account_preferences.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements AccountRepository {}

class _FakeNavigation implements AccountsNavigation {
  final opened = <Account>[];

  @override
  void openAccount(Account account) => opened.add(account);

  @override
  void openAccountTransactions(Account account) {}

  @override
  void openTransaction(Transaction transaction) {}
}

void main() {
  late _MockRepository repository;
  late _FakeNavigation navigation;
  late InMemoryKeyValueStore store;

  setUp(() {
    repository = _MockRepository();
    navigation = _FakeNavigation();
    store = InMemoryKeyValueStore();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) => tester.pumpApp(
    AccountsPage(
      createCubit: (_) => AccountsCubit(
        repository: repository,
        preferences: LocalAccountPreferences(store),
        analytics: const NoOpAnalyticsTracker(),
      ),
      navigation: navigation,
    ),
    localizationsDelegates: AccountsLocalizations.localizationsDelegates,
    locale: locale,
    textScale: textScale,
  );

  void stub(Result<List<Account>> result) => when(
    () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  final accounts = [
    account(id: 'a'),
    account(
      id: 'b',
      name: 'Platinum Credit',
      type: AccountType.credit,
      institution: 'American Express',
      balanceMinor: -99791,
    ),
  ];

  testWidgets('shows a skeleton, then net worth and grouped accounts', (
    tester,
  ) async {
    stub(Result.success(accounts));
    await pumpPage(tester);
    expect(find.byType(SkeletonGroup), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('NET WORTH'), findsOneWidget);
    expect(find.text('£1,419.07'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Credit cards'), findsOneWidget);
    expect(find.text('-£997.91'), findsOneWidget);

    await tester.tap(find.text('Platinum Credit'));
    expect(navigation.opened.single.id, 'b');
  });

  testWidgets('hiding balances masks every amount and persists', (
    tester,
  ) async {
    stub(Result.success(accounts));
    await pumpPage(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hide balances'));
    await tester.pumpAndSettle();

    expect(find.text('£1,419.07'), findsNothing);
    expect(find.text(AccountFormatting.mask), findsNWidgets(5));
    expect(await store.read('balances-hidden'), isTrue);
    expect(find.byTooltip('Show balances'), findsOneWidget);
  });

  testWidgets('error state retries and empty state renders', (tester) async {
    stub(const Result.failure(NetworkFailure()));
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your accounts."), findsOneWidget);

    stub(const Result.success([]));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No accounts linked'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Arabic', (tester) async {
    stub(Result.success(accounts));
    await pumpPage(tester, locale: const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('الحسابات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('الحسابات'))),
      TextDirection.rtl,
    );
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    stub(Result.success(accounts));
    await pumpPage(tester, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Platinum Credit'), findsOneWidget);
    expect(find.text('-£997.91'), findsOneWidget);
  });
}
