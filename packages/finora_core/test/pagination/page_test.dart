import 'package:finora_core/finora_core.dart';
import 'package:test/test.dart';

void main() {
  test('hasMore and nextOffset follow the total count', () {
    const page = Page<int>(items: [1, 2, 3], offset: 0, totalCount: 7);
    expect(page.hasMore, isTrue);
    expect(page.nextOffset, 3);
    const last = Page<int>(items: [7], offset: 6, totalCount: 7);
    expect(last.hasMore, isFalse);
  });

  test('map preserves pagination metadata', () {
    const page = Page<int>(items: [1, 2], offset: 2, totalCount: 10);
    final mapped = page.map((i) => 'n$i');
    expect(mapped.items, ['n1', 'n2']);
    expect(mapped.offset, 2);
    expect(mapped.totalCount, 10);
  });

  test('PageRequest.next advances by the limit', () {
    const request = PageRequest(offset: 0, limit: 25);
    expect(request.next, const PageRequest(offset: 25, limit: 25));
    expect(const PageRequest.first().limit, PageRequest.defaultLimit);
  });
}
