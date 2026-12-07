import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements NotificationRepository {}

void main() {
  late _MockRepository repository;
  late RecordingAnalyticsTracker analytics;

  final items = [
    notification(id: 'a', hoursAgo: 1),
    notification(id: 'b', hoursAgo: 2, isRead: true),
  ];

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalyticsTracker();
    when(
      () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Result.success(items));
  });

  NotificationsCubit build() =>
      NotificationsCubit(repository: repository, analytics: analytics);

  blocTest<NotificationsCubit, NotificationsState>(
    'load exposes the unread count',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [
      const NotificationsState(status: NotificationsStatus.loading),
      isA<NotificationsState>()
          .having((s) => s.status, 'status', NotificationsStatus.success)
          .having((s) => s.unreadCount, 'unread', 1),
    ],
  );

  test('markRead is optimistic and rolls back when the write fails', () async {
    when(
      () => repository.markRead('a'),
    ).thenAnswer((_) async => const Result.failure(OfflineFailure()));
    final cubit = build();
    await cubit.load();

    final pending = cubit.markRead('a');
    expect(cubit.state.unreadCount, 0, reason: 'applied before the write');
    expect(await pending, const OfflineFailure());
    expect(cubit.state.unreadCount, 1, reason: 'rolled back');
    expect(analytics.events.single.parameters, {'type': 'transaction'});
    await cubit.close();
  });

  test('markRead on an already-read item is a no-op', () async {
    final cubit = build();
    await cubit.load();
    expect(await cubit.markRead('b'), isNull);
    verifyNever(() => repository.markRead(any()));
    await cubit.close();
  });

  test('markAllRead clears every dot and keeps them on success', () async {
    when(
      () => repository.markAllRead(),
    ).thenAnswer((_) async => const Result.success(null));
    final cubit = build();
    await cubit.load();
    expect(await cubit.markAllRead(), isNull);
    expect(cubit.state.hasUnread, isFalse);
    expect(analytics.events.single.name, 'notifications_marked_all_read');
    await cubit.close();
  });

  test('a failed mark rolls back only its own notification', () async {
    when(
      () => repository.fetchAll(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer(
      (_) async => Result.success([
        notification(id: 'a', hoursAgo: 1),
        notification(id: 'c', hoursAgo: 3),
      ]),
    );
    final slow = Completer<Result<void>>();
    when(() => repository.markRead('a')).thenAnswer((_) => slow.future);
    when(
      () => repository.markRead('c'),
    ).thenAnswer((_) async => const Result.success(null));
    final cubit = build();
    await cubit.load();

    final pending = cubit.markRead('a');
    expect(await cubit.markRead('c'), isNull);
    expect(cubit.state.unreadCount, 0);

    slow.complete(const Result.failure(OfflineFailure()));
    expect(await pending, const OfflineFailure());
    expect(
      cubit.state.notifications.map((n) => n.isRead),
      [false, true],
      reason: 'only the failed mark is undone',
    );
    await cubit.close();
  });
}
