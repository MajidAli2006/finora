import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements TransactionRepository {}

void main() {
  late _MockRepository repository;
  late RecordingAnalyticsTracker analytics;

  final items = List.generate(
    30,
    (i) => transaction(
      id: 'txn-$i',
      date: clock.now().subtract(Duration(hours: i)),
    ),
  );

  setUpAll(() {
    registerFallbackValue(TransactionFilter.none);
    registerFallbackValue(const PageRequest.first());
  });

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalyticsTracker();
  });

  TransactionsBloc build({int pageSize = 25}) => TransactionsBloc(
    repository: repository,
    analytics: analytics,
    pageSize: pageSize,
    searchDebounce: const Duration(milliseconds: 50),
  );

  void stubPages() {
    when(
      () => repository.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) async {
      final filter = invocation.positionalArguments[0] as TransactionFilter;
      final page = invocation.positionalArguments[1] as PageRequest;
      final matching = items.where(filter.matches).toList();
      final end = (page.offset + page.limit).clamp(0, matching.length);
      return Result.success(
        Page(
          items: matching.sublist(page.offset.clamp(0, matching.length), end),
          offset: page.offset,
          totalCount: matching.length,
        ),
      );
    });
  }

  blocTest<TransactionsBloc, TransactionsState>(
    'started loads the first page',
    build: build,
    setUp: stubPages,
    act: (bloc) => bloc.add(const TransactionsStarted()),
    expect: () => [
      const TransactionsState(status: TransactionsStatus.loading),
      isA<TransactionsState>()
          .having((s) => s.status, 'status', TransactionsStatus.success)
          .having((s) => s.items.length, 'items', 25)
          .having((s) => s.hasMore, 'hasMore', true)
          .having((s) => s.nextOffset, 'nextOffset', 25),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'next page appends and stops when exhausted; duplicates are dropped',
    build: build,
    setUp: stubPages,
    act: (bloc) => bloc
      ..add(const TransactionsStarted())
      ..add(const TransactionsNextPageRequested())
      ..add(const TransactionsNextPageRequested()),
    skip: 2,
    verify: (bloc) {
      expect(bloc.state.items.length, 30);
      expect(bloc.state.hasMore, isFalse);
      verify(
        () => repository.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(2);
    },
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'initial failure yields failure status with no items',
    build: build,
    setUp: () => when(
      () => repository.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => const Result.failure(OfflineFailure())),
    act: (bloc) => bloc.add(const TransactionsStarted()),
    expect: () => [
      const TransactionsState(status: TransactionsStatus.loading),
      const TransactionsState(
        status: TransactionsStatus.failure,
        failure: OfflineFailure(),
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'load-more failure keeps the list and records loadMoreFailure',
    build: build,
    setUp: () {
      var calls = 0;
      when(
        () => repository.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          return Result.success(
            Page(items: items.take(25).toList(), offset: 0, totalCount: 30),
          );
        }
        return const Result.failure(NetworkFailure(message: 'down'));
      });
    },
    act: (bloc) => bloc
      ..add(const TransactionsStarted())
      ..add(const TransactionsNextPageRequested()),
    verify: (bloc) {
      expect(bloc.state.items.length, 25);
      expect(bloc.state.status, TransactionsStatus.success);
      expect(bloc.state.loadMoreFailure, isA<NetworkFailure>());
      expect(bloc.state.isLoadingMore, isFalse);
    },
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'search is debounced: three keystrokes cause one request',
    build: build,
    setUp: stubPages,
    act: (bloc) => bloc
      ..add(const TransactionsQueryChanged('t'))
      ..add(const TransactionsQueryChanged('te'))
      ..add(const TransactionsQueryChanged('tes')),
    wait: const Duration(milliseconds: 150),
    verify: (bloc) {
      expect(bloc.state.filter.query, 'tes');
      expect(analytics.events.single.name, 'transactions_searched');
      verify(
        () => repository.fetchPage(
          const TransactionFilter(query: 'tes'),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'changing the direction cancels the previous in-flight request',
    build: build,
    setUp: () {
      final tokens = <CancellationToken?>[];
      when(
        () => repository.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((invocation) async {
        final token =
            invocation.namedArguments[#cancelToken] as CancellationToken?;
        tokens.add(token);
        // The first request is slow; it resolves after cancellation.
        if (tokens.length == 1) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return const Result.failure(CancelledFailure());
        }
        return Result.success(
          Page(items: items.take(3).toList(), offset: 0, totalCount: 3),
        );
      });
      addTearDown(() => expect(tokens.first!.isCancelled, isTrue));
    },
    act: (bloc) => bloc
      ..add(const TransactionsStarted())
      ..add(const TransactionsDirectionChanged(TransactionDirection.expenses)),
    wait: const Duration(milliseconds: 200),
    verify: (bloc) {
      expect(bloc.state.status, TransactionsStatus.success);
      expect(bloc.state.filter.direction, TransactionDirection.expenses);
      expect(bloc.state.items.length, 3);
    },
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'toggling a category twice removes it and clearing resets user filters',
    build: build,
    setUp: stubPages,
    act: (bloc) => bloc
      ..add(const TransactionsCategoryToggled(TransactionCategory.dining))
      ..add(const TransactionsCategoryToggled(TransactionCategory.dining))
      ..add(const TransactionsDirectionChanged(TransactionDirection.income))
      ..add(const TransactionsFiltersCleared()),
    verify: (bloc) {
      expect(bloc.state.filter, TransactionFilter.none);
      expect(bloc.state.status, TransactionsStatus.success);
    },
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'refresh keeps items visible while reloading and clears the flag',
    build: build,
    setUp: stubPages,
    act: (bloc) async {
      bloc.add(const TransactionsStarted());
      await bloc.stream.firstWhere(
        (s) => s.status == TransactionsStatus.success,
      );
      bloc.add(const TransactionsRefreshed());
    },
    skip: 2,
    expect: () => [
      isA<TransactionsState>()
          .having((s) => s.isRefreshing, 'refreshing', true)
          .having((s) => s.items.length, 'items kept', 25),
      isA<TransactionsState>().having(
        (s) => s.isRefreshing,
        'refreshing',
        false,
      ),
    ],
  );

  test('closing the bloc cancels the in-flight token', () async {
    final completer = Completer<Result<Page<Transaction>>>();
    CancellationToken? token;
    when(
      () => repository.fetchPage(
        any(),
        any(),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((invocation) {
      token = invocation.namedArguments[#cancelToken] as CancellationToken?;
      return completer.future;
    });
    final bloc = build()..add(const TransactionsStarted());
    await Future<void>.delayed(Duration.zero);
    await bloc.close();
    expect(token?.isCancelled, isTrue);
    completer.complete(const Result.failure(CancelledFailure()));
  });

  blocTest<TransactionsBloc, TransactionsState>(
    'a row already shown is not appended again when pages overlap',
    build: () => build(pageSize: 10),
    setUp: () {
      when(
        () => repository.fetchPage(
          any(),
          any(),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((invocation) async {
        final page = invocation.positionalArguments[1] as PageRequest;
        // A row inserted at the top between requests shifts the second
        // page back by one, so it repeats the last row of the first.
        final start = page.offset == 0 ? 0 : page.offset - 1;
        return Result.success(
          Page(
            items: items.sublist(start, start + page.limit),
            offset: page.offset,
            totalCount: items.length,
          ),
        );
      });
    },
    act: (bloc) => bloc
      ..add(const TransactionsStarted())
      ..add(const TransactionsNextPageRequested()),
    skip: 2,
    verify: (bloc) {
      final ids = bloc.state.items.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'no duplicate rows');
      expect(ids.length, 19);
    },
  );
}
