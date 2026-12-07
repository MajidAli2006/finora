import 'dart:async';

import 'package:finora_accounts/finora_accounts.dart';
import 'package:finora_app/l10n/generated/app_localizations.dart';
import 'package:finora_app/src/app/app_lock_gate.dart';
import 'package:finora_app/src/navigation/app_router.dart';
import 'package:finora_authentication/finora_authentication.dart';
import 'package:finora_dashboard/finora_dashboard.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_feature_flags/finora_feature_flags.dart';
import 'package:finora_notifications/finora_notifications.dart';
import 'package:finora_savings_goals/finora_savings_goals.dart';
import 'package:finora_security/finora_security.dart';
import 'package:finora_settings/finora_settings.dart';
import 'package:finora_spending_insights/finora_spending_insights.dart';
import 'package:finora_transactions/finora_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';

/// Root widget: theme and locale follow the saved preferences, the router
/// follows the session, and the lock gate follows the biometric setting.
final class FinoraApp extends StatefulWidget {
  const FinoraApp({required this.getIt, super.key});

  final GetIt getIt;

  static const supportedLocales = [Locale('en'), Locale('ar')];

  static final localizationsDelegates = <LocalizationsDelegate<Object?>>[
    ...AppLocalizations.localizationsDelegates,
    ...DesignSystemLocalizations.localizationsDelegates,
    ...AuthenticationLocalizations.localizationsDelegates,
    ...DashboardLocalizations.localizationsDelegates,
    ...AccountsLocalizations.localizationsDelegates,
    ...TransactionsLocalizations.localizationsDelegates,
    ...SpendingInsightsLocalizations.localizationsDelegates,
    ...SavingsGoalsLocalizations.localizationsDelegates,
    ...NotificationsLocalizations.localizationsDelegates,
    ...SettingsLocalizations.localizationsDelegates,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  State<FinoraApp> createState() => _FinoraAppState();
}

class _FinoraAppState extends State<FinoraApp> {
  late final AppRouter _router;
  late final StreamSubscription<AppPreferences> _preferences;
  AppPreferences _current = AppPreferences.defaults;

  @override
  void initState() {
    super.initState();
    _router = AppRouter(getIt: widget.getIt);
    final repository = widget.getIt<PreferencesRepository>();
    _preferences = repository.changes.listen(_apply);
    unawaited(repository.load().then(_apply));
  }

  void _apply(AppPreferences preferences) {
    if (!mounted || preferences == _current) return;
    setState(() => _current = preferences);
  }

  @override
  void dispose() {
    unawaited(_preferences.cancel());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flags = widget.getIt<FeatureFlags>();
    final languageCode = _current.language.languageCode;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: FinoraTheme.light(),
      darkTheme: FinoraTheme.dark(),
      themeMode: switch (_current.theme) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      },
      locale: languageCode == null ? null : Locale(languageCode),
      supportedLocales: FinoraApp.supportedLocales,
      localizationsDelegates: FinoraApp.localizationsDelegates,
      routerConfig: _router.router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // Pages without an app bar still get status bar icons that match
        // the active theme.
        value: Theme.of(context).appBarTheme.systemOverlayStyle!,
        child: AppLockGate(
          controller: widget.getIt<AppLockController>(),
          biometrics: widget.getIt<BiometricAuthenticator>(),
          enabled:
              _current.biometricUnlockEnabled &&
              flags.isEnabled(FinoraFlags.biometricUnlock),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
