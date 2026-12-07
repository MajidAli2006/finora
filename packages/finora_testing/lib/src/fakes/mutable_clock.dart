import 'package:finora_core/finora_core.dart';

/// A [Clock] tests can move forward to exercise time-based behaviour.
final class MutableClock implements Clock {
  MutableClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration by) => current = current.add(by);
}
