import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_app/src/app/not_found_page.dart';
import 'package:finora_app/src/app/shell_scaffold.dart';
import 'package:finora_app/src/app/splash_page.dart';
import 'package:finora_app/src/config/environments.dart';
import 'package:finora_app/src/navigation/app_navigator.dart';
import 'package:finora_app/src/navigation/app_routes.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

/// Builds the router. Pages are assembled here from the container so that
/// features stay free of GetIt and of each other.
final class AppRouter {
  AppRouter({required GetIt getIt, String? initialLocation}) : _getIt = getIt {
    final sessions = getIt<SessionController>();
    router = GoRouter(
      initialLocation: initialLocation ?? AppRoutes.splash,
      refreshListenable: sessions,
      redirect: (context, state) => _redirect(sessions, state),
      errorBuilder: (context, state) =>
          NotFoundPage(onHome: () => context.go(AppRoutes.home)),
      routes: _routes(),
    );
    navigator = AppNavigator(router);
  }

  final GetIt _getIt;
  late final GoRouter router;
  late final AppNavigator navigator;

  void dispose() => router.dispose();

  T _get<T extends Object>() => _getIt<T>();

  FeatureFlags get _flags => _get<FeatureFlags>();

  String? _redirect(SessionController sessions, GoRouterState state) {
    final location = state.matchedLocation;
    if (!sessions.isRestored) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }
    final signedIn = sessions.isSignedIn;
    final public = AppRoutes.isPublic(location);
    if (!signedIn && !public) return AppRoutes.welcome;
    if (signedIn && (public || location == AppRoutes.splash)) {
      return AppRoutes.home;
    }
    return null;
  }

  List<RouteBase> _routes() => [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (context, state) => WelcomePage(
        createSignInCubit: _signInCubit,
        navigation: navigator,
        demoCredentials: _get<AppEnvironment>().useMockData
            ? Environments.demoCredentials
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (context, state) => SignInPage(
        createCubit: _signInCubit,
        navigation: navigator,
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => RegisterPage(
        createCubit: (_) => RegisterCubit(
          repository: _get<AuthRepository>(),
          analytics: _get<AnalyticsTracker>(),
        ),
        navigation: navigator,
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellScaffold(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => _dashboard(context),
              routes: [
                GoRoute(
                  path: 'transactions',
                  builder: _transactions,
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) => _transactionDetail(state),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'notifications',
                  builder: (context, state) => NotificationsPage(
                    cubit: _get<NotificationsCubit>(),
                    navigation: navigator,
                    clock: _get<Clock>(),
                    showDigest: _flags.isEnabled(
                      FinoraFlags.notificationDigest,
                    ),
                  ),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => _settings(),
                  routes: [
                    GoRoute(
                      path: 'flags',
                      builder: (context, state) =>
                          FeatureFlagInspectorPage(flags: _flags),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.accounts,
              builder: (context, state) => AccountsPage(
                createCubit: (_) => AccountsCubit(
                  repository: _get<AccountRepository>(),
                  preferences: _get<AccountPreferencesRepository>(),
                  analytics: _get<AnalyticsTracker>(),
                ),
                navigation: navigator,
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => _accountDetail(state),
                  routes: [
                    GoRoute(
                      path: 'transactions',
                      builder: _accountTransactions,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.insights,
              builder: (context, state) => SpendingInsightsPage(
                createCubit: (_) => SpendingInsightsCubit(
                  transactions: _get<TransactionRepository>(),
                  analytics: _get<AnalyticsTracker>(),
                  clock: _get<Clock>(),
                ),
                navigation: navigator,
                clock: _get<Clock>(),
                showForecast: _flags.isEnabled(FinoraFlags.spendingForecast),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.goals,
              builder: (context, state) => SavingsGoalsPage(
                createCubit: _goalsCubit,
                navigation: navigator,
                clock: _get<Clock>(),
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => SavingsGoalDetailPage(
                    goalId: state.pathParameters['id']!,
                    createCubit: _goalsCubit,
                    navigation: navigator,
                    clock: _get<Clock>(),
                    showSuggestions: _flags.isEnabled(
                      FinoraFlags.savingsGoalSuggestions,
                    ),
                    initial: state.extra as SavingsGoal?,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];

  SignInCubit _signInCubit(BuildContext _) => SignInCubit(
    repository: _get<AuthRepository>(),
    analytics: _get<AnalyticsTracker>(),
  );

  SavingsGoalsCubit _goalsCubit(BuildContext _) => SavingsGoalsCubit(
    repository: _get<SavingsGoalRepository>(),
    analytics: _get<AnalyticsTracker>(),
  );

  Widget _dashboard(BuildContext context) {
    final session = _get<SessionController>();
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      bloc: _get<NotificationsCubit>(),
      builder: (context, notifications) => DashboardPage(
        createCubit: (_) => DashboardCubit(
          accounts: _get<AccountRepository>(),
          preferences: _get<AccountPreferencesRepository>(),
          transactions: _get<TransactionRepository>(),
          goals: _get<SavingsGoalRepository>(),
          analytics: _get<AnalyticsTracker>(),
        ),
        navigation: navigator,
        clock: _get<Clock>(),
        displayName: session.user?.displayName ?? '',
        unreadNotifications: notifications.unreadCount,
      ),
    );
  }

  Widget _transactions(BuildContext context, GoRouterState state) {
    final query = state.uri.queryParameters;
    final categoryKey = query['category'];
    final from = DateTime.tryParse(query['from'] ?? '');
    final to = DateTime.tryParse(query['to'] ?? '');
    final filter = TransactionFilter(
      categories: categoryKey == null
          ? const {}
          : {TransactionCategory.fromKey(categoryKey)},
      range: from != null && to != null
          ? DateRange(start: from, end: to)
          : null,
    );
    final page = TransactionsPage(
      createBloc: (_) => _transactionsBloc(filter),
      navigation: navigator,
      clock: _get<Clock>(),
      showHeader: categoryKey == null,
    );
    if (categoryKey == null) return page;
    final l10n = AppLocalizations.of(context);
    final category = TransactionCategory.fromKey(categoryKey);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.categoryActivity(
            category.label(TransactionsLocalizations.of(context)),
          ),
        ),
      ),
      body: page,
    );
  }

  Widget _accountTransactions(BuildContext context, GoRouterState state) {
    final account = state.extra as Account?;
    final id = state.pathParameters['id']!;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          account == null
              ? l10n.navActivity
              : l10n.accountActivity(account.name),
        ),
      ),
      body: TransactionsPage(
        createBloc: (_) => _transactionsBloc(TransactionFilter(accountId: id)),
        navigation: navigator,
        clock: _get<Clock>(),
        showHeader: false,
      ),
    );
  }

  TransactionsBloc _transactionsBloc(TransactionFilter filter) =>
      TransactionsBloc(
        repository: _get<TransactionRepository>(),
        analytics: _get<AnalyticsTracker>(),
        initialFilter: filter,
        pageSize: _flags.valueOf(FinoraFlags.transactionsPageSize),
      );

  Widget _transactionDetail(GoRouterState state) => TransactionDetailPage(
    createCubit: (_) => TransactionDetailCubit(
      repository: _get<TransactionRepository>(),
      transactionId: state.pathParameters['id']!,
      initial: state.extra as Transaction?,
    ),
  );

  Widget _accountDetail(GoRouterState state) => AccountDetailPage(
    createCubit: (_) => AccountDetailCubit(
      accounts: _get<AccountRepository>(),
      transactions: _get<TransactionRepository>(),
      clock: _get<Clock>(),
      accountId: state.pathParameters['id']!,
      initial: state.extra as Account?,
    ),
    navigation: navigator,
    clock: _get<Clock>(),
  );

  Widget _settings() {
    final session = _get<SessionController>();
    final environment = _get<AppEnvironment>();
    return SettingsPage(
      createCubit: (_) => SettingsCubit(
        preferences: _get<PreferencesRepository>(),
        biometrics: _get<BiometricAuthenticator>(),
        analytics: _get<AnalyticsTracker>(),
      ),
      navigation: navigator,
      onSignOut: session.signOut,
      appVersion: Environments.appVersion,
      showDeveloperTools: environment.showDeveloperTools,
      displayName: session.user?.displayName,
      email: session.user?.email,
    );
  }
}
