import 'package:dio/dio.dart';
import 'package:finora_networking/src/auth/auth_token_store.dart';
import 'package:finora_networking/src/auth/token_refresh_coordinator.dart';

/// Attaches the bearer token and transparently retries once after a
/// successful refresh when the server answers 401.
///
/// Requests can opt out (login, refresh itself) with
/// `options.extra[AuthInterceptor.skipAuthKey] = true`.
///
/// This is a plain [Interceptor], not a `QueuedInterceptor`: the replayed
/// request re-enters the chain, and a queued `onError` awaiting that replay
/// would deadlock with the replay's own error handling. Serialising refreshes
/// is the [TokenRefreshCoordinator]'s job instead.
final class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStore,
    required this._refreshCoordinator,
  });

  static const skipAuthKey = 'skipAuth';
  static const _retriedKey = 'authRetried';

  final Dio _dio;
  final AuthTokenStore _tokenStore;
  final TokenRefreshCoordinator _refreshCoordinator;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] == true) return handler.next(options);
    final token = await _tokenStore.readAccessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = options.extra[_retriedKey] == true;
    final skipsAuth = options.extra[skipAuthKey] == true;
    if (!isUnauthorized || alreadyRetried || skipsAuth) {
      return handler.next(err);
    }

    final newToken = await _refreshCoordinator.refresh();
    if (newToken == null) {
      return handler.next(err);
    }

    options.extra[_retriedKey] = true;
    options.headers['Authorization'] = 'Bearer $newToken';
    try {
      final response = await _dio.fetch<Object?>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
