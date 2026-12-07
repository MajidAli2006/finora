import 'package:equatable/equatable.dart';

/// One page of results plus enough metadata to request the next one.
final class Page<T> extends Equatable {
  const Page({
    required this.items,
    required this.offset,
    required this.totalCount,
  });

  const Page.empty() : this(items: const [], offset: 0, totalCount: 0);

  final List<T> items;
  final int offset;
  final int totalCount;

  bool get hasMore => offset + items.length < totalCount;

  int get nextOffset => offset + items.length;

  Page<R> map<R>(R Function(T item) transform) => Page(
    items: items.map(transform).toList(growable: false),
    offset: offset,
    totalCount: totalCount,
  );

  @override
  List<Object?> get props => [items, offset, totalCount];
}
