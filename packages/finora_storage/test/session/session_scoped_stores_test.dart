import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordingStore implements SessionScopedStore {
  int cleared = 0;

  @override
  Future<void> clearSessionData() async => cleared++;
}

void main() {
  test('register returns the store it was given', () {
    final stores = SessionScopedStores();
    final store = _RecordingStore();
    expect(identical(stores.register(store), store), isTrue);
  });

  test('length counts the registered stores', () {
    final stores = SessionScopedStores()
      ..register(_RecordingStore())
      ..register(_RecordingStore());
    expect(stores.length, 2);
  });

  test('clearAll clears every registered store once', () async {
    final stores = SessionScopedStores();
    final a = stores.register(_RecordingStore());
    final b = stores.register(_RecordingStore());

    await stores.clearAll();

    expect(a.cleared, 1);
    expect(b.cleared, 1);
  });

  test('clearAll on an empty set is a no-op', () async {
    await expectLater(SessionScopedStores().clearAll(), completes);
  });
}
