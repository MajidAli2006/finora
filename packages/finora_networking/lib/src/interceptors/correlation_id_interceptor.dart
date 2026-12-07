import 'package:dio/dio.dart';
import 'package:finora_core/finora_core.dart';

/// Tags every request with a unique id so client logs and server logs can be
/// joined when investigating an incident.
final class CorrelationIdInterceptor extends Interceptor {
  CorrelationIdInterceptor({required this._idGenerator});

  static const headerName = 'X-Correlation-Id';
  static const extraKey = 'correlationId';

  final IdGenerator _idGenerator;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // A retried request keeps its original id so the attempts group together.
    final existing = options.extra[extraKey] as String?;
    final id = existing ?? _idGenerator.next();
    options.extra[extraKey] = id;
    options.headers[headerName] = id;
    handler.next(options);
  }
}
