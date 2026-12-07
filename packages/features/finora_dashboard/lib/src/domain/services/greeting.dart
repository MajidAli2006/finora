enum GreetingPeriod { morning, afternoon, evening }

/// Time-of-day greeting rules, kept out of the widget so the boundaries are
/// tested once.
abstract final class Greeting {
  static GreetingPeriod periodFor(DateTime time) => switch (time.hour) {
    < 5 => GreetingPeriod.evening,
    < 12 => GreetingPeriod.morning,
    < 18 => GreetingPeriod.afternoon,
    _ => GreetingPeriod.evening,
  };

  /// The part of a display name worth greeting someone by.
  static String firstName(String displayName) {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.split(RegExp(r'\s+')).first;
  }
}
