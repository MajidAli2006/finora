import 'package:finora_core/src/logging/log_level.dart';

/// Minimal structured logging contract. Packages log through this instead of
/// `print`/`debugPrint`, so the app decides where output goes (console,
/// Crashlytics, nowhere) and sensitive values can be redacted centrally.
abstract interface class Logger {
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  });
}

extension LoggerConvenience on Logger {
  void debug(String message, {String? tag}) =>
      log(LogLevel.debug, message, tag: tag);

  void info(String message, {String? tag}) =>
      log(LogLevel.info, message, tag: tag);

  void warning(String message, {String? tag, Object? error}) =>
      log(LogLevel.warning, message, tag: tag, error: error);

  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) => log(
    LogLevel.error,
    message,
    tag: tag,
    error: error,
    stackTrace: stackTrace,
  );
}

/// Discards everything; the default in production until a crash reporter is
/// configured.
final class NoOpLogger implements Logger {
  const NoOpLogger();

  @override
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

/// Writes formatted lines through `sink` (defaults to `print`). Lines below
/// [minimumLevel] are dropped. Used in demo/development builds only.
final class ConsoleLogger implements Logger {
  const ConsoleLogger({this.minimumLevel = LogLevel.debug, this.sink});

  final LogLevel minimumLevel;

  /// Destination for formatted lines; `print` when null.
  final void Function(String line)? sink;

  @override
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level == LogLevel.none || !(level >= minimumLevel)) return;
    final buffer = StringBuffer()
      ..write('[${level.name.toUpperCase()}]')
      ..write(tag == null ? ' ' : ' [$tag] ')
      ..write(message);
    if (error != null) buffer.write(' | $error');
    if (stackTrace != null) buffer.write('\n$stackTrace');
    final write = sink ?? _defaultSink;
    write(buffer.toString());
  }

  // ignore: avoid_print, the console logger's whole purpose is console output.
  static void _defaultSink(String line) => print(line);
}
