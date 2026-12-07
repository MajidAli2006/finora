import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_analytics/finora_analytics.dart';
import 'package:finora_app/src/config/flag_defaults.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_app/src/session/session_token_store.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_storage/finora_storage.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

/// Builds the object graph in a fixed, readable order: platform services,
/// cross-cutting packages, then one module per feature. Nothing here is
/// looked up lazily from inside a feature; features receive what they need
/// through their `register*Module` functions.
abstract final class CompositionRoot {
  static Future<GetIt> configure(
    AppEnvironment environment, {
    GetIt? container,
    KeyValueStore? keyValueStore,
    SecureStore? secureStore,
    BiometricAuthenticator? biometrics,
  }) async {
    final getIt = container ?? GetIt.instance;

    _registerCore(getIt, environment);
    await _registerStorage(getIt, keyValueStore);
    _registerSecurity(getIt, secureStore, biometrics);
    _registerNetworking(getIt, environment);
    _registerFeatureFlags(getIt, environment);
    _registerAnalytics(getIt, environment);

    registerAuthenticationModule(getIt);
    registerAccountsModule(getIt);
    registerTransactionsModule(getIt);
    registerSavingsGoalsModule(getIt);
    registerNotificationsModule(getIt);
    registerSettingsModule(getIt);

    _registerAppServices(getIt);
    await getIt<FeatureFlags>().load();
    return getIt;
  }

  static void _registerCore(GetIt getIt, AppEnvironment environment) {
    getIt
      ..registerSingleton<AppEnvironment>(environment)
      ..registerSingleton<Clock>(const SystemClock())
      ..registerSingleton<Logger>(
        ConsoleLogger(minimumLevel: environment.logLevel),
      )
      ..registerSingleton<IdGenerator>(RandomIdGenerator());
  }

  static Future<void> _registerStorage(
    GetIt getIt,
    KeyValueStore? provided,
  ) async {
    // Feature modules register their caches here so that everything one
    // person's session wrote can be cleared in one call when it ends.
    getIt.registerSingleton<SessionScopedStores>(SessionScopedStores());
    if (provided != null) {
      getIt.registerSingleton<KeyValueStore>(provided);
      return;
    }
    final hive = HiveStorage(subDirectory: 'finora');
    await hive.initialise();
    final store = await hive.openStore('finora');
    getIt.registerSingleton<KeyValueStore>(store);
  }

  static void _registerSecurity(
    GetIt getIt,
    SecureStore? secureStore,
    BiometricAuthenticator? biometrics,
  ) {
    final clock = getIt<Clock>();
    getIt
      ..registerSingleton<SecureStore>(secureStore ?? FlutterSecureStore())
      ..registerSingleton<SessionStore>(
        SecureSessionStore(getIt<SecureStore>()),
      )
      ..registerSingleton<SessionManager>(
        SessionManager(
          store: getIt<SessionStore>(),
          clock: clock,
          // Browsers keep tabs alive for days; shorter inactivity windows
          // bound the exposure of a token in web storage.
          policy: kIsWeb ? const SessionPolicy.web() : const SessionPolicy(),
        ),
        dispose: (manager) => manager.dispose(),
      )
      ..registerSingleton<BiometricAuthenticator>(
        biometrics ??
            (kIsWeb
                ? const UnsupportedBiometricAuthenticator()
                : LocalAuthBiometricAuthenticator()),
      )
      ..registerSingleton<AppLockController>(AppLockController(clock: clock));
  }

  static void _registerNetworking(GetIt getIt, AppEnvironment environment) {
    getIt
      ..registerLazySingleton<ConnectivityMonitor>(
        () => ConnectivityPlusMonitor(Connectivity()),
      )
      ..registerLazySingleton<ApiClient>(() {
        final logger = getIt<Logger>();
        final sessions = getIt<SessionManager>();
        final config = NetworkConfig(
          baseUrl: environment.apiBaseUrl,
          connectTimeout: environment.connectTimeout,
          receiveTimeout: environment.receiveTimeout,
        );
        // The refresh call goes through a bare client so it can never be
        // intercepted into refreshing itself.
        final renewer = RemoteSessionRenewer(
          client: DioApiClient(createDio(config)),
          clock: getIt<Clock>(),
        );
        final tokenStore = SessionTokenStore(sessions, renewer.renew);
        final dio = createDio(config);
        dio.interceptors.addAll([
          CorrelationIdInterceptor(idGenerator: getIt<IdGenerator>()),
          AuthInterceptor(
            dio: dio,
            tokenStore: tokenStore,
            refreshCoordinator: TokenRefreshCoordinator(
              refresher: tokenStore,
              onSessionExpired: () => unawaited(
                sessions.end(reason: SessionEndReason.refreshFailed),
              ),
            ),
          ),
          RetryInterceptor(dio: dio),
          NetworkLoggingInterceptor(
            logger: logger,
            clock: getIt<Clock>(),
            logBodies: environment.isDevelopment,
          ),
        ]);
        return DioApiClient(dio);
      });
  }

  static void _registerFeatureFlags(GetIt getIt, AppEnvironment environment) {
    getIt.registerSingleton<FeatureFlags>(
      FeatureFlags(
        registry: FinoraFlags.all,
        overrides: environment.showDeveloperTools
            ? OverrideFeatureFlagSource(
                PrefixedKeyValueStore(
                  delegate: getIt<KeyValueStore>(),
                  prefix: 'flags',
                ),
              )
            : null,
        environment: FlagDefaults.forEnvironment(environment),
      ),
      dispose: (flags) => flags.dispose(),
    );
  }

  static void _registerAnalytics(GetIt getIt, AppEnvironment environment) {
    getIt.registerSingleton<AnalyticsTracker>(
      environment.isProduction
          ? const NoOpAnalyticsTracker()
          : LoggingAnalyticsTracker(getIt<Logger>()),
    );
  }

  static void _registerAppServices(GetIt getIt) {
    getIt
      ..registerSingleton<SessionController>(
        SessionController(
          sessions: getIt<SessionManager>(),
          auth: getIt<AuthRepository>(),
          logger: getIt<Logger>(),
          onSessionEnded: () => _forgetSessionData(getIt),
        ),
        dispose: (controller) => controller.dispose(),
      )
      // Shared between the shell badge and the inbox screen, and replaced
      // whenever a session ends so one person's inbox never leaks into the
      // next.
      ..registerLazySingleton<NotificationsCubit>(
        () => NotificationsCubit(
          repository: getIt<NotificationRepository>(),
          analytics: getIt<AnalyticsTracker>(),
        ),
        dispose: (cubit) => cubit.close(),
      );
  }

  /// Everything that belongs to the person who was signed in goes when
  /// their session ends, however it ends: cached data on disk and the
  /// per-session objects the container holds.
  static Future<void> _forgetSessionData(GetIt getIt) async {
    await getIt<SessionScopedStores>().clearAll();
    if (getIt.isRegistered<NotificationsCubit>()) {
      await getIt.resetLazySingleton<NotificationsCubit>();
    }
  }
}
