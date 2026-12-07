import 'package:bloc_test/bloc_test.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fixtures.dart';

class _MockRepository extends Mock implements TransactionRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  blocTest<TransactionDetailCubit, TransactionDetailState>(
    'loads the transaction by id',
    build: () =>
        TransactionDetailCubit(repository: repository, transactionId: 'txn-1'),
    setUp: () => when(
      () => repository.fetchById('txn-1'),
    ).thenAnswer((_) async => Result.success(transaction())),
    act: (cubit) => cubit.load(),
    expect: () => [TransactionDetailLoaded(transaction())],
  );

  blocTest<TransactionDetailCubit, TransactionDetailState>(
    'starts loaded when given the transaction and skips the request',
    build: () => TransactionDetailCubit(
      repository: repository,
      transactionId: 'txn-1',
      initial: transaction(),
    ),
    act: (cubit) => cubit.load(),
    expect: () => <TransactionDetailState>[],
    verify: (_) => verifyNever(() => repository.fetchById(any())),
  );

  blocTest<TransactionDetailCubit, TransactionDetailState>(
    'reports failures',
    build: () =>
        TransactionDetailCubit(repository: repository, transactionId: 'x'),
    setUp: () => when(
      () => repository.fetchById('x'),
    ).thenAnswer((_) async => const Result.failure(NotFoundFailure())),
    act: (cubit) => cubit.load(),
    expect: () => [const TransactionDetailFailed(NotFoundFailure())],
  );
}
