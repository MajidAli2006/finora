import 'package:finora_notifications/finora_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fixtures.dart';

void main() {
  final now = clock.now();

  test('bySection orders newest first into today, this week and earlier', () {
    final groups = NotificationGrouping.bySection([
      notification(id: 'old', hoursAgo: 24 * 20),
      notification(id: 'yesterday', hoursAgo: 30),
      notification(id: 'now', hoursAgo: 1),
      notification(id: 'morning', hoursAgo: 8),
    ], now: now);

    expect(groups.map((g) => g.section), [
      NotificationSection.today,
      NotificationSection.thisWeek,
      NotificationSection.earlier,
    ]);
    expect(groups.first.items.map((n) => n.id), ['now', 'morning']);
    expect(groups[1].items.single.id, 'yesterday');
    expect(groups.last.items.single.id, 'old');
  });

  test('bySection omits empty sections', () {
    final groups = NotificationGrouping.bySection([
      notification(id: 'a', hoursAgo: 48),
    ], now: now);
    expect(groups.single.section, NotificationSection.thisWeek);
  });

  test('unread counts ignore read items and group by type', () {
    final items = [
      notification(id: 'a', hoursAgo: 1),
      notification(id: 'b', hoursAgo: 2, type: NotificationType.goal),
      notification(id: 'c', hoursAgo: 3, isRead: true),
      notification(id: 'd', hoursAgo: 4, type: NotificationType.goal),
    ];
    expect(NotificationGrouping.unreadCount(items), 3);
    expect(NotificationGrouping.unreadByType(items), {
      NotificationType.transaction: 1,
      NotificationType.goal: 2,
    });
  });

  test('unknown notification types fall back to system', () {
    expect(NotificationType.fromKey('promo'), NotificationType.system);
  });
}
