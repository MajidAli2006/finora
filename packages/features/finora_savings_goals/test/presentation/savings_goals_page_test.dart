import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements SavingsGoalRepository {}

class _FakeNavigation implements SavingsGoalsNavigation {
  final opened = <SavingsGoal>[];
  int closed = 0;

  @override
  void openGoal(SavingsGoal goal) => opened.add(goal);

  @override
  void closeGoal() => closed++;
}

void main() {
  late _MockRepository repository;
  late _FakeNavigation navigation;

  setUpAll(() {
    registerFallbackValue(
      NewSavingsGoal(
        name: '',
        icon: GoalIcon.other,
        target: gbp(1),
        colorIndex: 0,
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    navigation = _FakeNavigation();
  });

  void stubAll(Result<List<SavingsGoal>> result) => when(
    () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  SavingsGoalsCubit createCubit(BuildContext _) => SavingsGoalsCubit(
    repository: repository,
    analytics: const NoOpAnalyticsTracker(),
  );

  Future<void> pumpList(WidgetTester tester, {double textScale = 1}) =>
      tester.pumpApp(
        SavingsGoalsPage(
          createCubit: createCubit,
          navigation: navigation,
          clock: clock,
        ),
        localizationsDelegates:
            SavingsGoalsLocalizations.localizationsDelegates,
        textScale: textScale,
      );

  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    stubAll(Result.success([goal(), goal(id: 'goal-2', name: 'Rainy day')]));
    await pumpList(tester, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(GoalCard), findsWidgets);
  });

  testWidgets('lists goals with pace and totals, and opens one', (
    tester,
  ) async {
    stubAll(Result.success([goal(), goal(id: 'done', savedMinor: 450000)]));
    await pumpList(tester);
    expect(find.byType(SkeletonGroup), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Saved so far'), findsOneWidget);
    expect(find.text('£7,375.00'), findsOneWidget);
    expect(find.text('Ahead'), findsOneWidget);
    expect(find.text('Funded'), findsOneWidget);

    await tester.tap(find.byType(GoalCard).first);
    expect(navigation.opened.single.id, 'goal-japan');
  });

  testWidgets('the form validates, then creates a goal', (tester) async {
    stubAll(const Result.success([]));
    final created = goal(id: 'new', name: 'Camera', savedMinor: 0);
    when(() => repository.create(any())).thenAnswer(
      (_) async => Result.success(created),
    );
    await pumpList(tester);
    await tester.pumpAndSettle();
    expect(find.text('No goals yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('goal-submit')));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));

    await tester.enterText(find.byKey(const ValueKey('goal-name')), 'Camera');
    await tester.enterText(find.byKey(const ValueKey('goal-target')), '800');
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('goal-submit')));
    await tester.pumpAndSettle();

    final submitted =
        verify(() => repository.create(captureAny())).captured.single
            as NewSavingsGoal;
    expect(submitted.name, 'Camera');
    expect(submitted.target, gbp(80000));
    expect(submitted.deadline, isNull);
    expect(find.byType(GoalFormSheet), findsNothing);
    expect(find.text('Camera'), findsOneWidget);
  });

  testWidgets('error state offers a retry', (tester) async {
    stubAll(const Result.failure(NetworkFailure()));
    await pumpList(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your goals."), findsOneWidget);

    stubAll(Result.success([goal()]));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Trip to Japan'), findsOneWidget);
  });

  group('detail page', () {
    Future<void> pumpDetail(
      WidgetTester tester, {
      required bool showSuggestions,
      SavingsGoal? initial,
    }) => tester.pumpApp(
      SavingsGoalDetailPage(
        goalId: 'goal-japan',
        createCubit: createCubit,
        navigation: navigation,
        clock: clock,
        showSuggestions: showSuggestions,
        initial: initial,
      ),
      localizationsDelegates: SavingsGoalsLocalizations.localizationsDelegates,
    );

    testWidgets('shows the suggestion only when enabled', (tester) async {
      stubAll(Result.success([goal()]));
      await pumpDetail(tester, showSuggestions: true, initial: goal());
      expect(find.text('Trip to Japan'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Suggested monthly contribution'), findsOneWidget);
      expect(find.textContaining('£325.00'), findsOneWidget);

      await pumpDetail(tester, showSuggestions: false);
      await tester.pumpAndSettle();
      expect(find.text('Suggested monthly contribution'), findsNothing);
    });

    testWidgets('adds money through the sheet', (tester) async {
      stubAll(Result.success([goal()]));
      when(() => repository.contribute('goal-japan', gbp(5000))).thenAnswer(
        (_) async => Result.success(goal(savedMinor: 292500)),
      );
      await pumpDetail(tester, showSuggestions: false);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add money'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('contribute-amount')),
        '50',
      );
      await tester.tap(find.byKey(const ValueKey('contribute-submit')));
      await tester.pumpAndSettle();

      expect(find.byType(ContributeSheet), findsNothing);
      expect(find.text('£2,925.00'), findsOneWidget);
    });

    testWidgets('deleting confirms, then leaves the page', (tester) async {
      stubAll(Result.success([goal()]));
      when(
        () => repository.delete('goal-japan'),
      ).thenAnswer((_) async => const Result.success(null));
      await pumpDetail(tester, showSuggestions: false);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete goal'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete goal'));
      await tester.pump();
      await tester.pump();

      verify(() => repository.delete('goal-japan')).called(1);
      expect(navigation.closed, 1);
    });
  });
}
