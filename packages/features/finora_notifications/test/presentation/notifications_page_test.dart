import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_testing/finora_testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements NotificationRepository {}

class _FakeNavigation implements NotificationsNavigation {
  final opened = <AppNotification>[];

  @override
  void openNotification(AppNotification notification) =>
      opened.add(notification);
}

void main() {
  late _MockRepository repository;
  late _FakeNavigation navigation;
  late NotificationsCubit cubit;

  setUp(() {
    repository = _MockRepository();
    navigation = _FakeNavigation();
    cubit = NotificationsCubit(
      repository: repository,
      analytics: const NoOpAnalyticsTracker(),
    );
  });

  tearDown(() => cubit.close());

  Future<void> pumpPage(
    WidgetTester tester, {
    bool showDigest = false,
    double textScale = 1,
  }) => tester.pumpApp(
    NotificationsPage(
      cubit: cubit,
      navigation: navigation,
      clock: clock,
      showDigest: showDigest,
    ),
    localizationsDelegates: NotificationsLocalizations.localizationsDelegates,
    textScale: textScale,
  );

  void stub(Result<List<AppNotification>> result) => when(
    () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
  ).thenAnswer((_) async => result);

  testWidgets('groups by recency, opens and marks read, marks all read', (
    tester,
  ) async {
    stub(
      Result.success([
        notification(id: 'a', hoursAgo: 1),
        notification(
          id: 'b',
          hoursAgo: 40,
          type: NotificationType.goal,
          title: 'Goal reached',
        ),
      ]),
    );
    when(
      () => repository.markRead(any()),
    ).thenAnswer((_) async => const Result.success(null));
    when(
      () => repository.markAllRead(),
    ).thenAnswer((_) async => const Result.success(null));
    await pumpPage(tester);
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Mark all as read'), findsOneWidget);

    await tester.tap(find.text('Large payment'));
    await tester.pumpAndSettle();
    expect(navigation.opened.single.id, 'a');
    expect(cubit.state.unreadCount, 1);

    await tester.tap(find.text('Mark all as read'));
    await tester.pumpAndSettle();
    expect(cubit.state.hasUnread, isFalse);
    expect(find.text('Mark all as read'), findsNothing);
  });

  testWidgets('digest card summarises unread by type when enabled', (
    tester,
  ) async {
    stub(
      Result.success([
        notification(id: 'a', hoursAgo: 1),
        notification(id: 'b', hoursAgo: 2, type: NotificationType.goal),
        notification(id: 'c', hoursAgo: 3, isRead: true),
      ]),
    );
    await pumpPage(tester, showDigest: true);
    await tester.pumpAndSettle();
    expect(find.text('Daily digest'), findsOneWidget);
    expect(find.text('2 unread notifications.'), findsOneWidget);
    expect(find.text('Transactions · 1'), findsOneWidget);
    expect(find.text('Goals · 1'), findsOneWidget);
  });

  testWidgets('empty and error states', (tester) async {
    stub(const Result.failure(NetworkFailure()));
    await pumpPage(tester);
    await tester.pumpAndSettle();
    expect(find.text("We couldn't load your notifications."), findsOneWidget);

    stub(const Result.success([]));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });
  // 300% is the largest iOS accessibility size; the page must still lay
  // out with no clipped or overflowing text.
  testWidgets('lays out at 300% text without overflowing', (tester) async {
    stub(
      Result.success([
        notification(id: 'a', hoursAgo: 1),
        notification(id: 'b', hoursAgo: 40, type: NotificationType.goal),
      ]),
    );
    await pumpPage(tester, showDigest: true, textScale: 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(NotificationTile), findsWidgets);
  });
}
