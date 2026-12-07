import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockTransactions extends Mock implements TransactionRepository {}

class _FakeNavigation implements SpendingInsightsNavigation {
  final opened = <(TransactionCategory, DateRange)>[];

  @override
  void openCategoryTransactions(
    TransactionCategory category,
    DateRange range,
  ) => opened.add((category, range));
}

void main() {
  late _MockTransactions transactions;
  late _FakeNavigation navigation;

  setUpAll(() => registerFallbackValue(DateRange.month(clock.now())));

  setUp(() {
    transactions = _MockTransactions();
    navigation = _FakeNavigation();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool showForecast = false,
    double textScale = 1,
  }) => tester.pumpApp(
    SpendingInsightsPage(
      createCubit: (_) => SpendingInsightsCubit(
        transactions: transactions,
        analytics: const NoOpAnalyticsTracker(),
        clock: clock,
      ),
      navigation: navigation,
      clock: clock,
      showForecast: showForecast,
    ),
    localizationsDelegates: [
      ...SpendingInsightsLocalizations.localizationsDelegates,
      ...TransactionsLocalizations.localizationsDelegates,
    ],
    height: 1600,
    textScale: textScale,
  );

  testWidgets('renders totals, breakdown and the forecast when enabled', (
    tester,
  ) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Result.success(juneTransactions));
    await pump(tester, showForecast: true);
    await tester.pumpAndSettle();

    expect(find.text('£125.00'), findsWidgets);
    expect(find.text('£3,000.00'), findsOneWidget);
    expect(find.byType(DonutChart), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('Top merchants'), findsOneWidget);
    expect(find.textContaining('£250.00'), findsOneWidget);
  });

  testWidgets('hides the forecast when the app does not enable it', (
    tester,
  ) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Result.success(juneTransactions));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Month-end forecast'), findsNothing);
  });

  testWidgets('tapping a legend row twice opens that category', (
    tester,
  ) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Result.success(juneTransactions));
    await pump(tester);
    await tester.pumpAndSettle();

    final dining = find.widgetWithText(FinoraListTile, 'Dining');
    await tester.ensureVisible(dining);
    await tester.tap(dining);
    await tester.pumpAndSettle();
    expect(navigation.opened, isEmpty);
    await tester.tap(dining);
    await tester.pumpAndSettle();
    expect(navigation.opened.single.$1, TransactionCategory.dining);
    expect(navigation.opened.single.$2, DateRange.month(clock.now()));
  });

  testWidgets('shows the empty state when nothing was spent', (tester) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Nothing to analyse yet'), findsOneWidget);
  });

  testWidgets('shows a retryable error', (tester) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your insights."), findsOneWidget);
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    when(
      () => transactions.fetchInRange(
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => Result.success(juneTransactions));
    await pump(tester, showForecast: true, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(StatTile), findsNWidgets(4));
  });
}
