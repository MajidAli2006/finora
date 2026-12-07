import 'package:finora_security/finora_security.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockStorage storage;
  late FlutterSecureStore store;

  setUp(() {
    storage = _MockStorage();
    store = FlutterSecureStore(storage: storage);
  });

  test('delegates read, write, delete and deleteAll', () async {
    when(() => storage.read(key: 'k')).thenAnswer((_) async => 'v');
    when(() => storage.write(key: 'k', value: 'v')).thenAnswer((_) async {});
    when(() => storage.delete(key: 'k')).thenAnswer((_) async {});
    when(storage.deleteAll).thenAnswer((_) async {});

    expect(await store.read('k'), 'v');
    await store.write('k', 'v');
    await store.delete('k');
    await store.deleteAll();
    verify(() => storage.write(key: 'k', value: 'v')).called(1);
    verify(() => storage.delete(key: 'k')).called(1);
    verify(storage.deleteAll).called(1);
  });

  test('wraps platform failures in SecureStorageException', () async {
    when(
      () => storage.read(key: 'k'),
    ).thenThrow(PlatformException(code: 'keychain'));
    expect(() => store.read('k'), throwsA(isA<SecureStorageException>()));
  });

  test('InMemorySecureStore behaves like the contract', () async {
    final memory = InMemorySecureStore();
    await memory.write('a', '1');
    expect(await memory.read('a'), '1');
    await memory.delete('a');
    expect(await memory.read('a'), isNull);
    await memory.write('b', '2');
    await memory.deleteAll();
    expect(await memory.read('b'), isNull);
  });
}
