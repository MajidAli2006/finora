/// HTTP infrastructure for Finora.
///
/// Data sources depend on `ApiClient`; the composition root builds a
/// `DioApiClient` through `createDio` with the interceptors it needs. Nothing
/// outside this package handles a `DioException`.
library;

export 'src/auth/auth_token_store.dart';
export 'src/auth/token_refresh_coordinator.dart';
export 'src/client/api_client.dart';
export 'src/client/dio_api_client.dart';
export 'src/client/dio_factory.dart';
export 'src/client/network_config.dart';
export 'src/connectivity/connectivity_monitor.dart';
export 'src/connectivity/connectivity_plus_monitor.dart';
export 'src/exceptions/network_exception.dart';
export 'src/exceptions/network_exception_mapper.dart';
export 'src/interceptors/auth_interceptor.dart';
export 'src/interceptors/correlation_id_interceptor.dart';
export 'src/interceptors/network_logging_interceptor.dart';
export 'src/interceptors/retry_interceptor.dart';
export 'src/interceptors/retry_policy.dart';
