import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/src/domain/entities/app_notification.dart';
import 'package:finora_notifications/src/domain/repositories/notification_repository.dart';
import 'package:finora_notifications/src/presentation/bloc/notifications_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inbox state. Read marks are applied optimistically: the dot disappears
/// the instant the user taps, and is restored only if the write fails.
/// That is safe because read state is low-stakes and reversible. A rollback
/// touches only the notifications that write marked, as they are in the
/// current state, so it never undoes a concurrent mark or refresh.
final class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required this._repository,
    required this._analytics,
  }) : super(const NotificationsState());

  final NotificationRepository _repository;
  final AnalyticsTracker _analytics;
  CancellationToken? _inFlight;
  int _requestNumber = 0;

  Future<void> load() async {
    emit(
      state.copyWith(status: NotificationsStatus.loading, failure: () => null),
    );
    await _fetch();
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    await _fetch();
  }

  /// Returns the failure when the write did not stick, after rolling back.
  Future<Failure?> markRead(String id) async {
    final target = state.notifications.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return null;
    emit(state.copyWith(notifications: _marked(state.notifications, {id})));
    _analytics.track(
      AnalyticsEvent(
        'notification_opened',
        parameters: {'type': target.type.key},
      ),
    );
    final result = await _repository.markRead(id);
    if (isClosed) return result.failureOrNull;
    if (result case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          notifications: _marked(state.notifications, {id}, read: false),
        ),
      );
      return failure;
    }
    return null;
  }

  Future<Failure?> markAllRead() async {
    final unread = {
      for (final n in state.notifications)
        if (!n.isRead) n.id,
    };
    if (unread.isEmpty) return null;
    emit(
      state.copyWith(notifications: _marked(state.notifications, unread)),
    );
    _analytics.track(AnalyticsEvent('notifications_marked_all_read'));
    final result = await _repository.markAllRead();
    if (isClosed) return result.failureOrNull;
    if (result case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          notifications: _marked(state.notifications, unread, read: false),
        ),
      );
      return failure;
    }
    return null;
  }

  static List<AppNotification> _marked(
    List<AppNotification> notifications,
    Set<String> ids, {
    bool read = true,
  }) => [
    for (final n in notifications)
      if (ids.contains(n.id)) n.copyWith(isRead: read) else n,
  ];

  Future<void> _fetch() async {
    _inFlight?.cancel();
    final token = _inFlight = CancellationToken();
    final request = ++_requestNumber;
    final result = await _repository.fetchAll(cancelToken: token);
    if (isClosed || request != _requestNumber) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: NotificationsStatus.success,
            notifications: value,
            isRefreshing: false,
            failure: () => null,
          ),
        );
      case FailureResult(failure: CancelledFailure()):
        break;
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: state.notifications.isEmpty
                ? NotificationsStatus.failure
                : NotificationsStatus.success,
            isRefreshing: false,
            failure: () => failure,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
