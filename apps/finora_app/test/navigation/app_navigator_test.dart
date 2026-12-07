import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_app/src/navigation/app_navigator.dart';
import 'package:finora_app/src/navigation/app_routes.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockGoRouter extends Mock implements GoRouter {}

void main() {
  late _MockGoRouter router;
  late AppNavigator navigator;

  final now = DateTime(2026, 6, 15);
  final account = Account(
    id: 'acc-1',
    name: 'Everyday',
    type: AccountType.current,
    institution: 'Bank',
    maskedNumber: '1234',
    balance: Money.fromMajor(10, Currency.gbp),
    openingBalance: Money.fromMajor(10, Currency.gbp),
    colorIndex: 0,
    lastUpdated: now,
  );
  final transaction = Transaction(
    id: 'tx-1',
    accountId: 'acc-1',
    merchant: 'Shop',
    category: TransactionCategory.groceries,
    amount: Money.fromMajor(-5, Currency.gbp),
    date: now,
    status: TransactionStatus.cleared,
  );
  final goal = SavingsGoal(
    id: 'goal-1',
    name: 'Bike',
    icon: GoalIcon.bike,
    target: Money.fromMajor(100, Currency.gbp),
    saved: const Money.zero(Currency.gbp),
    createdAt: now,
    colorIndex: 0,
  );

  AppNotification notification(NotificationType type, {String? reference}) =>
      AppNotification(
        id: 'n-${type.name}',
        type: type,
        title: 't',
        body: 'b',
        receivedAt: now,
        isRead: false,
        referenceId: reference,
      );

  setUp(() {
    router = _MockGoRouter();
    navigator = AppNavigator(router);
    when(
      () => router.push<Object?>(any(), extra: any(named: 'extra')),
    ).thenAnswer((_) async => null);
    when(() => router.go(any(), extra: any(named: 'extra'))).thenReturn(null);
    when(() => router.pop<Object?>(any())).thenReturn(null);
  });

  group('AppNavigator', () {
    test('tab sections switch with go, so no history piles up', () {
      navigator
        ..openAccounts()
        ..openInsights()
        ..openGoals();
      verifyInOrder([
        () => router.go(AppRoutes.accounts),
        () => router.go(AppRoutes.insights),
        () => router.go(AppRoutes.goals),
      ]);
      verifyNever(
        () => router.push<Object?>(any(), extra: any(named: 'extra')),
      );
    });

    test('detail screens are pushed with the entity as extra so the page can '
        'render before it refetches', () {
      navigator
        ..openAccount(account)
        ..openTransaction(transaction)
        ..openGoal(goal);
      verify(
        () => router.push<Object?>(AppRoutes.account('acc-1'), extra: account),
      ).called(1);
      verify(
        () => router.push<Object?>(
          AppRoutes.transaction('tx-1'),
          extra: transaction,
        ),
      ).called(1);
      verify(
        () => router.push<Object?>(AppRoutes.goal('goal-1'), extra: goal),
      ).called(1);
    });

    test(
      'a category drill-down encodes the category and range in the query',
      () {
        final range = DateRange(
          start: DateTime(2026, 5),
          end: DateTime(2026, 6),
        );
        navigator.openCategoryTransactions(TransactionCategory.dining, range);
        final captured =
            verify(
                  () => router.push<Object?>(
                    captureAny(),
                    extra: any(named: 'extra'),
                  ),
                ).captured.single
                as String;
        final uri = Uri.parse(captured);
        expect(uri.path, AppRoutes.homeTransactions);
        expect(uri.queryParameters['category'], 'dining');
        expect(uri.queryParameters['from'], range.start.toIso8601String());
        expect(uri.queryParameters['to'], range.end.toIso8601String());
      },
    );

    test(
      'notifications deep-link by type and ignore ones with no reference',
      () {
        navigator
          ..openNotification(
            notification(NotificationType.goal, reference: 'g'),
          )
          ..openNotification(
            notification(NotificationType.transaction, reference: 't'),
          )
          ..openNotification(
            notification(NotificationType.budget, reference: 'x'),
          )
          ..openNotification(
            notification(NotificationType.security, reference: 'x'),
          )
          ..openNotification(
            notification(NotificationType.system, reference: 'x'),
          )
          ..openNotification(notification(NotificationType.goal));
        verify(() => router.push<Object?>(AppRoutes.goal('g'))).called(1);
        verify(
          () => router.push<Object?>(AppRoutes.transaction('t')),
        ).called(1);
        verify(() => router.go(AppRoutes.insights)).called(1);
        verify(() => router.push<Object?>(AppRoutes.homeSettings)).called(1);
        verifyNoMoreInteractions(router);
      },
    );

    test('closing a goal pops rather than navigating to the list', () {
      navigator.closeGoal();
      verify(() => router.pop<Object?>()).called(1);
      verifyNever(() => router.go(any()));
    });
  });
}
