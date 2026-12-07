import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('RandomIdGenerator yields 32 hex characters and distinct values', () {
    final generator = RandomIdGenerator();
    final a = generator.next();
    final b = generator.next();
    expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(a, isNot(b));
  });

  test('SequentialIdGenerator counts up with the prefix', () {
    final generator = SequentialIdGenerator(prefix: 'txn');
    expect(generator.next(), 'txn-1');
    expect(generator.next(), 'txn-2');
  });
}
