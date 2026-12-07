import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('drops messages below the minimum level', () {
    final lines = <String>[];
    ConsoleLogger(minimumLevel: LogLevel.warning, sink: lines.add)
      ..debug('d')
      ..info('i')
      ..warning('w')
      ..error('e');
    expect(lines, hasLength(2));
    expect(lines.first, startsWith('[WARNING]'));
  });

  test('includes tag and error in the line', () {
    final lines = <String>[];
    ConsoleLogger(sink: lines.add).error('failed', tag: 'net', error: 'cause');
    expect(lines.single, '[ERROR] [net] failed | cause');
  });

  test('LogLevel.none is never written', () {
    final lines = <String>[];
    ConsoleLogger(sink: lines.add).log(LogLevel.none, 'x');
    expect(lines, isEmpty);
  });
}
