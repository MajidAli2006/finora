/// Source of the current time, injected so business rules that depend on
/// "today" (goal deadlines, cache freshness, month boundaries) are testable.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Returns a fixed instant; intended for tests and fixture generation.
final class FixedClock implements Clock {
  const FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}
