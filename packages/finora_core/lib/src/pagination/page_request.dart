import 'package:equatable/equatable.dart';

/// Cursor-less offset pagination request. Offsets are enough for a dataset
/// that changes rarely; a cursor variant would slot in beside this class.
final class PageRequest extends Equatable {
  const PageRequest({required this.offset, required this.limit})
    : assert(offset >= 0, 'offset must be >= 0'),
      assert(limit > 0, 'limit must be > 0');

  const PageRequest.first({int limit = defaultLimit})
    : this(offset: 0, limit: limit);

  static const defaultLimit = 25;

  final int offset;
  final int limit;

  PageRequest get next => PageRequest(offset: offset + limit, limit: limit);

  @override
  List<Object?> get props => [offset, limit];
}
