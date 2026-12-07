import 'dart:math';

/// Generates identifiers for locally created entities (goals, demo
/// transactions). Injected so tests and fixtures can produce stable ids.
abstract interface class IdGenerator {
  String next();
}

/// 128-bit random identifier rendered as 32 hex characters. Uses
/// [Random.secure] so ids are unguessable without a uuid dependency.
final class RandomIdGenerator implements IdGenerator {
  RandomIdGenerator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  @override
  String next() {
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

/// Sequential ids (`prefix-1`, `prefix-2`, ...) for deterministic tests.
final class SequentialIdGenerator implements IdGenerator {
  SequentialIdGenerator({this.prefix = 'id'});

  final String prefix;
  int _counter = 0;

  @override
  String next() => '$prefix-${++_counter}';
}
