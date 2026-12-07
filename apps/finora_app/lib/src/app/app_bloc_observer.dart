import 'package:finora_core/finora_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Routes bloc errors into the app logger. Transitions are deliberately not
/// logged: states can carry balances, and logs leave the device.
final class AppBlocObserver extends BlocObserver {
  const AppBlocObserver(this._logger);

  final Logger _logger;

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    _logger.log(
      LogLevel.error,
      'Unhandled error in ${bloc.runtimeType}',
      tag: 'bloc',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
