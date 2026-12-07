import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements TransactionRepository {}

class _FakeNavigation implements TransactionsNavigation {
  final opened = <Transaction>[];

  @override
  void openTransaction(Transaction transaction) => opened.add(transaction);
}

void main() {
  late _MockRepository repository;
  late _FakeNavigation navigation;

  setUpAll(() {
    registerFallbackValue(TransactionFilter.none);
    registerFallbackValue(const PageRequest.first());
  });

  setUp(() {
    repository = _MockRepository();
    navigation = _FakeNavigation();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) => tester.pumpApp(
    TransactionsPage(
      createBloc: (_) => TransactionsBloc(
        repository: repository,
        analytics: const NoOpAnalyticsTracker(),
      ),
      navigation: navigation,
      clock: clock,
    ),
    localizationsDelegates: TransactionsLocalizations.localizationsDelegates,
    locale: locale,
    textScale: textScale,
  );

  void stubSuccess(List<Transaction> items) =>
      when(
        () => repository.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Result.success(
          Page(items: items, offset: 0, totalCount: items.length),
        ),
      );

  testWidgets('shows skeletons, then grouped rows, and opens a row', (
    tester,
  ) async {
    stubSuccess([
      transaction(id: 'a'),
      transaction(
        id: 'b',
        merchant: 'Northwind Ltd',
        category: TransactionCategory.income,
        amountMinor: 342000,
        date: clock.now().subtract(const Duration(days: 1)),
      ),
    ]);
    await pumpPage(tester);
    expect(find.byType(TransactionsSkeleton), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Tesco'), findsOneWidget);
    expect(find.text('+£3,420.00'), findsOneWidget);
    await tester.tap(find.text('Tesco'));
    expect(navigation.opened.single.id, 'a');
  });

  testWidgets('empty state and error state with retry', (tester) async {
    when(
      () => repository.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => const Result.failure(NetworkFailure(message: 'x')),
    );
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your transactions."), findsOneWidget);

    stubSuccess(const []);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
  });

  testWidgets('searching filters and the no-results state can clear', (
    tester,
  ) async {
    stubSuccess([transaction(id: 'a')]);
    await pumpPage(tester);
    await tester.pumpAndSettle();
    when(
      () => repository.fetchPage(
        const TransactionFilter(query: 'zzz'),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Result.success(Page<Transaction>.empty()));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('No matches'), findsOneWidget);
    await tester.tap(find.widgetWithText(FinoraButton, 'Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Tesco'), findsOneWidget);
  });

  testWidgets('renders right-to-left in Arabic', (tester) async {
    stubSuccess([transaction(id: 'a')]);
    await pumpPage(tester, locale: const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('المعاملات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('المعاملات'))),
      TextDirection.rtl,
    );
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    stubSuccess([
      transaction(id: 'a', merchant: 'Riverside Lettings Management'),
      transaction(id: 'b', amountMinor: -142500),
    ]);
    await pumpPage(tester, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The header and filters fill the first screen at this size, so the
    // list has to be scrolled into view before its tiles are built.
    await tester.scrollUntilVisible(
      find.text('Riverside Lettings Management'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TransactionTile), findsWidgets);
  });
}
