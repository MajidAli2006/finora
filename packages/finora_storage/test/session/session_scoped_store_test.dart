import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

final class _RecordingStore implements SessionScopedStore {
  int cleared = 0;

  @override
  Future<void> clearSessionData() async => cleared++;
}

void main() {
  group('SessionScopedStores', () {
    test('register returns the store it was given', () {
      final stores = SessionScopedStores();
      final store = _RecordingStore();
      expect(identical(stores.register(store), store), isTrue);
    });

    test('length counts registrations', () {
      final stores = SessionScopedStores();
      expect(stores.length, 0);
      stores
        ..register(_RecordingStore())
        ..register(_RecordingStore());
      expect(stores.length, 2);
    });

    test('clearAll clears every registered store once', () async {
      final stores = SessionScopedStores();
      final first = stores.register(_RecordingStore());
      final second = stores.register(_RecordingStore());
      await stores.clearAll();
      expect(first.cleared, 1);
      expect(second.cleared, 1);
    });

    test('clearAll with nothing registered completes', () async {
      await SessionScopedStores().clearAll();
    });
  });
}
