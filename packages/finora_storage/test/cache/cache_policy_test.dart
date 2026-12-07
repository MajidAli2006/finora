import 'package:finora_storage/finora_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final storedAt = DateTime(2026, 1, 1, 12);
  final entry = CacheEntry<int>(value: 1, storedAt: storedAt);

  test('entries younger than the TTL are fresh, older are not', () {
    const policy = CachePolicy(timeToLive: Duration(minutes: 5));
    expect(
      policy.isFresh(entry, now: storedAt.add(const Duration(minutes: 4))),
      isTrue,
    );
    expect(
      policy.isFresh(entry, now: storedAt.add(const Duration(minutes: 5))),
      isFalse,
    );
  });

  test('alwaysRevalidate is never fresh', () {
    expect(
      const CachePolicy.alwaysRevalidate().isFresh(entry, now: storedAt),
      isFalse,
    );
  });

  test('indefinite is always fresh', () {
    final farFuture = storedAt.add(const Duration(days: 3650));
    expect(
      const CachePolicy.indefinite().isFresh(entry, now: farFuture),
      isTrue,
    );
  });
}
