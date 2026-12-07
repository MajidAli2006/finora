import 'package:dio/dio.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_adapter.dart';

final class _RecordingLogger implements Logger {
  final List<String> lines = [];

  @override
  void log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    lines.add('${level.name}:$message');
  }
}

void main() {
  late _RecordingLogger logger;

  Dio build(ScriptedAdapter adapter, {bool logBodies = false}) => dioWith(
    adapter,
    interceptors: [
      NetworkLoggingInterceptor(
        logger: logger,
        clock: FixedClock(DateTime(2026)),
        logBodies: logBodies,
      ),
    ],
  );

  setUp(() => logger = _RecordingLogger());

  test('logs request and response lines without bodies by default', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, {'password': 'x'}),
    ]);
    await build(adapter).post<Object?>('/login', data: {'password': 'secret'});
    expect(logger.lines, hasLength(2));
    expect(logger.lines.first, contains('→ POST'));
    expect(logger.lines.last, contains('← 200 POST'));
    expect(logger.lines.join(), isNot(contains('secret')));
    expect(logger.lines.join(), isNot(contains('body=')));
  });

  test('redacts sensitive fields when bodies are logged', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, {'accessToken': 'tok', 'name': 'Ada'}),
    ]);
    await build(
      adapter,
      logBodies: true,
    ).post<Object?>('/login', data: {'password': 'secret', 'email': 'a@b.c'});
    final joined = logger.lines.join('\n');
    expect(joined, isNot(contains('secret')));
    expect(joined, isNot(contains('tok')));
    expect(joined, contains('[REDACTED]'));
    expect(joined, contains('a@b.c'));
    expect(joined, contains('Ada'));
  });

  test('errors log at warning level with redacted headers', () async {
    final adapter = ScriptedAdapter([const ScriptedResponse(500)]);
    final dio = build(adapter);
    await expectLater(
      dio.get<Object?>(
        '/x',
        options: Options(headers: {'Authorization': 'Bearer t'}),
      ),
      throwsA(isA<DioException>()),
    );
    final errorLine = logger.lines.firstWhere((l) => l.startsWith('warning:'));
    expect(errorLine, contains('✕ 500 GET'));
    expect(errorLine, isNot(contains('Bearer t')));
    expect(errorLine, contains('[REDACTED]'));
  });
}
