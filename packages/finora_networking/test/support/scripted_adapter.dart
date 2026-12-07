import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One scripted answer: a response with a status/body, an error thrown at
/// transport level (simulating a timeout or connection failure), or a request
/// that never answers until it is cancelled.
sealed class Scripted {
  const Scripted();
}

final class ScriptedResponse extends Scripted {
  const ScriptedResponse(this.statusCode, [this.body]);
  final int statusCode;
  final Object? body;
}

final class ScriptedTransportError extends Scripted {
  const ScriptedTransportError(this.type);
  final DioExceptionType type;
}

/// Holds the request open until Dio cancels it, the way a real adapter does
/// for a server that never answers.
final class ScriptedPending extends Scripted {
  const ScriptedPending();
}

/// [HttpClientAdapter] that replays a script and records every request, so
/// interceptor behaviour is tested through Dio's real pipeline.
final class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this._script);

  final List<Scripted> _script;
  final List<RequestOptions> requests = [];

  /// Headers as they were when each request reached the adapter; retries
  /// mutate the shared [RequestOptions], so [requests] alone cannot show the
  /// first attempt's headers.
  final List<Map<String, Object?>> sentHeaders = [];
  int _index = 0;

  int get callCount => requests.length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    sentHeaders.add(Map<String, Object?>.of(options.headers));
    if (_index >= _script.length) {
      throw StateError('ScriptedAdapter ran out of answers');
    }
    final step = _script[_index++];
    switch (step) {
      case ScriptedResponse(:final statusCode, :final body):
        return ResponseBody.fromString(
          body == null ? '' : jsonEncode(body),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      case ScriptedTransportError(:final type):
        throw DioException(requestOptions: options, type: type);
      case ScriptedPending():
        await (cancelFuture ?? Completer<void>().future);
        throw DioException.requestCancelled(
          requestOptions: options,
          reason: 'cancelled while pending',
        );
    }
  }

  @override
  void close({bool force = false}) {}
}

Dio dioWith(
  ScriptedAdapter adapter, {
  List<Interceptor> interceptors = const [],
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  dio.interceptors.addAll(interceptors);
  return dio;
}
