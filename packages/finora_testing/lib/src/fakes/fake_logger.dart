import 'package:finora_core/finora_core.dart';

/// Captures log calls so tests can assert on what was reported.
final class FakeLogger implements Logger {
  final List<({LogLevel level, String message, String? tag, Object? error})>
  entries = [];

  @override
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    entries.add((level: level, message: message, tag: tag, error: error));
  }

  Iterable<String> messagesAt(LogLevel level) =>
      entries.where((e) => e.level == level).map((e) => e.message);
}
