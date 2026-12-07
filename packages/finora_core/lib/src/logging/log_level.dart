enum LogLevel implements Comparable<LogLevel> {
  debug,
  info,
  warning,
  error,
  none;

  @override
  int compareTo(LogLevel other) => index.compareTo(other.index);

  bool operator >=(LogLevel other) => index >= other.index;
}
