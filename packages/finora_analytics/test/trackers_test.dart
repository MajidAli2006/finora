import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:flutter_test/flutter_test.dart';

final class _ThrowingTracker implements AnalyticsTracker {
  @override
  void track(AnalyticsEvent event) => throw StateError('backend down');

  @override
  void setUserId(String? userId) => throw StateError('backend down');

  @override
  void setUserProperty(String name, String? value) =>
      throw StateError('backend down');
}

void main() {
  test(
    'CompositeAnalyticsTracker delivers to every tracker and survives a '
    'failing one',
    () {
      final recording = RecordingAnalyticsTracker();
      CompositeAnalyticsTracker([_ThrowingTracker(), recording])
        ..track(AnalyticsEvent('login'))
        ..setUserId('u1')
        ..setUserProperty('plan', 'free');
      expect(recording.events.single.name, 'login');
      expect(recording.userId, 'u1');
      expect(recording.userProperties, {'plan': 'free'});
    },
  );

  test('LoggingAnalyticsTracker writes events at debug level with a tag', () {
    final lines = <String>[];
    LoggingAnalyticsTracker(ConsoleLogger(sink: lines.add))
      ..track(AnalyticsEvent('login', parameters: const {'method': 'demo'}))
      ..setUserId(null);
    expect(lines.first, '[DEBUG] [analytics] login {method: demo}');
    expect(lines.last, contains('user=(none)'));
  });

  test('NoOpAnalyticsTracker accepts everything silently', () {
    const NoOpAnalyticsTracker()
      ..track(AnalyticsEvent('x'))
      ..setUserId('u')
      ..setUserProperty('a', null);
  });
}
