import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/src/domain/entities/transaction_filter.dart';
import 'package:finora_transactions/src/domain/repositories/transaction_repository.dart';
import 'package:finora_transactions/src/presentation/bloc/debounce_transformer.dart';
import 'package:finora_transactions/src/presentation/bloc/transactions_event.dart';
import 'package:finora_transactions/src/presentation/bloc/transactions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:finora_transactions/src/presentation/bloc/transactions_event.dart';
export 'package:finora_transactions/src/presentation/bloc/transactions_state.dart';

/// Drives the transaction list.
///
/// Concurrency is explicit per event: the first load and "load more" are
/// droppable (a second tap while loading is ignored), refresh and filter
/// changes are restartable (the newest wins and the older request is
/// cancelled through its token), and search is debounced.
final class TransactionsBloc
    extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc({
    required this._repository,
    required this._analytics,
    TransactionFilter initialFilter = TransactionFilter.none,
    this.pageSize = PageRequest.defaultLimit,
    Duration searchDebounce = const Duration(milliseconds: 350),
  }) : super(TransactionsState(filter: initialFilter)) {
    on<TransactionsStarted>(_onStarted, transformer: droppable());
    on<TransactionsRefreshed>(_onRefreshed, transformer: restartable());
    on<TransactionsNextPageRequested>(_onNextPage, transformer: droppable());
    on<TransactionsQueryChanged>(
      _onQueryChanged,
      transformer: debounceRestartable(searchDebounce),
    );
    on<TransactionsDirectionChanged>(
      _onDirectionChanged,
      transformer: restartable(),
    );
    on<TransactionsCategoryToggled>(
      _onCategoryToggled,
      transformer: restartable(),
    );
    on<TransactionsFiltersCleared>(
      _onFiltersCleared,
      transformer: restartable(),
    );
  }

  final TransactionRepository _repository;
  final AnalyticsTracker _analytics;
  final int pageSize;
  CancellationToken? _inFlight;

  Future<void> _onStarted(
    TransactionsStarted event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TransactionsStatus.loading,
        failure: () => null,
        loadMoreFailure: () => null,
      ),
    );
    await _loadFirstPage(state.filter, emit);
  }

  Future<void> _onRefreshed(
    TransactionsRefreshed event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true, loadMoreFailure: () => null));
    await _loadFirstPage(state.filter, emit);
  }

  Future<void> _onNextPage(
    TransactionsNextPageRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status != TransactionsStatus.success) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));
    final token = _replaceToken();
    final result = await _repository.fetchPage(
      state.filter,
      PageRequest(offset: state.nextOffset, limit: pageSize),
      cancelToken: token,
    );
    if (emit.isDone) return;
    switch (result) {
      case Success(:final value):
        // Offset paging over a list that can change between requests may
        // repeat a row at a page boundary; the list keeps the first copy.
        final known = {for (final item in state.items) item.id};
        emit(
          state.copyWith(
            items: [
              ...state.items,
              ...value.items.where((item) => !known.contains(item.id)),
            ],
            nextOffset: value.nextOffset,
            hasMore: value.hasMore,
            isLoadingMore: false,
          ),
        );
      case FailureResult(failure: CancelledFailure()):
        emit(state.copyWith(isLoadingMore: false));
      case FailureResult(:final failure):
        emit(
          state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
        );
    }
  }

  Future<void> _onQueryChanged(
    TransactionsQueryChanged event,
    Emitter<TransactionsState> emit,
  ) async {
    final query = event.query.trim();
    if (query == state.filter.query) return;
    if (query.isNotEmpty) {
      _analytics.track(AnalyticsEvent('transactions_searched'));
    }
    await _applyFilter(state.filter.copyWith(query: query), emit);
  }

  Future<void> _onDirectionChanged(
    TransactionsDirectionChanged event,
    Emitter<TransactionsState> emit,
  ) async {
    if (event.direction == state.filter.direction) return;
    await _applyFilter(state.filter.copyWith(direction: event.direction), emit);
  }

  Future<void> _onCategoryToggled(
    TransactionsCategoryToggled event,
    Emitter<TransactionsState> emit,
  ) async {
    final categories = {...state.filter.categories};
    if (!categories.remove(event.category)) categories.add(event.category);
    await _applyFilter(state.filter.copyWith(categories: categories), emit);
  }

  Future<void> _onFiltersCleared(
    TransactionsFiltersCleared event,
    Emitter<TransactionsState> emit,
  ) async {
    if (!state.filter.hasUserFilters) return;
    await _applyFilter(
      TransactionFilter(accountId: state.filter.accountId),
      emit,
    );
  }

  Future<void> _applyFilter(
    TransactionFilter filter,
    Emitter<TransactionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TransactionsStatus.loading,
        filter: filter,
        items: const [],
        nextOffset: 0,
        hasMore: false,
        failure: () => null,
        loadMoreFailure: () => null,
      ),
    );
    await _loadFirstPage(filter, emit);
  }

  Future<void> _loadFirstPage(
    TransactionFilter filter,
    Emitter<TransactionsState> emit,
  ) async {
    final token = _replaceToken();
    final result = await _repository.fetchPage(
      filter,
      PageRequest.first(limit: pageSize),
      cancelToken: token,
    );
    if (emit.isDone) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: TransactionsStatus.success,
            items: value.items,
            nextOffset: value.nextOffset,
            hasMore: value.hasMore,
            isRefreshing: false,
            failure: () => null,
          ),
        );
      case FailureResult(failure: CancelledFailure()):
        // A newer request superseded this one; its result will arrive.
        break;
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: state.items.isEmpty
                ? TransactionsStatus.failure
                : TransactionsStatus.success,
            isRefreshing: false,
            failure: () => failure,
          ),
        );
    }
  }

  CancellationToken _replaceToken() {
    _inFlight?.cancel();
    return _inFlight = CancellationToken();
  }

  @override
  Future<void> close() {
    _inFlight?.cancel();
    return super.close();
  }
}
