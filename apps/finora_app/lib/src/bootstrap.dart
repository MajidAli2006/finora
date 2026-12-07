import 'dart:async';

import 'package:finora_app/src/app/app_bloc_observer.dart';
import 'package:finora_app/src/app/finora_app.dart';
import 'package:finora_app/src/config/environments.dart';
import 'package:finora_app/src/di/composition_root.dart';
import 'package:finora_app/src/session/session_controller.dart';
import 'package:finora_core/finora_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shared start-up for every flavour. Firebase is initialised only when the
/// environment asks for it *and* options were supplied, so the demo runs
/// with no credentials at all.
Future<void> bootstrap(
  AppEnvironment environment, {
  FirebaseOptions? firebaseOptions,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  if (environment.isProduction &&
      environment.apiBaseUrl == Environments.placeholderApiUrl) {
    throw StateError(
      'Production builds need --dart-define=FINORA_API_URL; refusing to '
      'start against the placeholder host.',
    );
  }

  final getIt = await CompositionRoot.configure(environment);
  final logger = getIt<Logger>();

  FlutterError.onError = (details) {
    logger.log(
      LogLevel.error,
      details.exceptionAsString(),
      tag: 'flutter',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.log(
      LogLevel.error,
      'Uncaught error',
      tag: 'platform',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };
  Bloc.observer = AppBlocObserver(logger);

  if (environment.firebaseEnabled && firebaseOptions != null) {
    try {
      await Firebase.initializeApp(options: firebaseOptions);
    } on Object catch (error, stackTrace) {
      logger.log(
        LogLevel.error,
        'Firebase failed to initialise; continuing without it',
        tag: 'firebase',
        error: error,
        stackTrace: stackTrace,
      );
    }
  } else if (environment.firebaseEnabled) {
    logger.log(
      LogLevel.warning,
      'Firebase requested but no options supplied; running without it',
      tag: 'firebase',
    );
  }

  await getIt<SessionController>().restore();
  runApp(FinoraApp(getIt: getIt));
}
