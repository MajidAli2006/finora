import 'package:dio/dio.dart';
import 'package:finora_core/finora_core.dart';

/// Logs one line per request outcome through the app [Logger].
///
/// Headers are redacted by key, bodies are only logged when [logBodies] is
/// true (development builds) and even then pass through the redactor, so an
/// access token or account number never lands in a log file.
final class NetworkLoggingInterceptor extends Interceptor {
  NetworkLoggingInterceptor({
    required this._logger,
    required this._clock,
    this.logBodies = false,
    this._redactor = const SensitiveDataRedactor(),
  });

  static const _startedAtKey = 'loggingStartedAt';
  static const _tag = 'http';

  final Logger _logger;
  final Clock _clock;
  final SensitiveDataRedactor _redactor;
  final bool logBodies;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = _clock.now();
    final buffer = StringBuffer('→ ${options.method} ${options.uri}');
    if (logBodies && options.data != null) {
      buffer.write(' body=${_redactor.redact(options.data)}');
    }
    _logger.debug(buffer.toString(), tag: _tag);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    final buffer = StringBuffer(
      '← ${response.statusCode} ${options.method} ${options.uri} '
      '(${_elapsed(options)}ms)',
    );
    if (logBodies) buffer.write(' body=${_redactor.redact(response.data)}');
    _logger.debug(buffer.toString(), tag: _tag);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final status = err.response?.statusCode;
    final headers = _redactor.redactHeaders(options.headers);
    _logger.warning(
      '✕ ${status ?? err.type.name} ${options.method} ${options.uri} '
      '(${_elapsed(options)}ms) headers=$headers',
      tag: _tag,
    );
    handler.next(err);
  }

  int _elapsed(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey] as DateTime?;
    if (startedAt == null) return 0;
    return _clock.now().difference(startedAt).inMilliseconds;
  }
}
