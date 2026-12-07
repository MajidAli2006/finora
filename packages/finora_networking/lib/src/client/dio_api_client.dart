import 'dart:async';

import 'package:dio/dio.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/src/client/api_client.dart';
import 'package:finora_networking/src/exceptions/network_exception.dart';
import 'package:finora_networking/src/exceptions/network_exception_mapper.dart';

/// [ApiClient] backed by Dio. Every call funnels through [_run] so the
/// exception mapping lives in exactly one place.
///
/// Each request gets its own Dio [CancelToken], wired to the caller's
/// [CancellationToken]; cancelling the latter cancels the in-flight request
/// and surfaces as a [RequestCancelledException].
final class DioApiClient implements ApiClient {
  const DioApiClient(this._dio);

  final Dio _dio;

  @override
  Future<JsonObject> getObject(
    String path, {
    Map<String, Object?>? query,
    CancellationToken? cancelToken,
  }) => _run(
    (dioToken) => _dio.get<Object?>(
      path,
      queryParameters: query,
      cancelToken: dioToken,
    ),
    cancelToken,
    (data) => _asObject(data, path),
  );

  @override
  Future<List<JsonObject>> getList(
    String path, {
    Map<String, Object?>? query,
    CancellationToken? cancelToken,
  }) => _run(
    (dioToken) => _dio.get<Object?>(
      path,
      queryParameters: query,
      cancelToken: dioToken,
    ),
    cancelToken,
    (data) => _asList(data, path),
  );

  @override
  Future<JsonObject> post(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  }) => _run(
    (dioToken) => _dio.post<Object?>(path, data: body, cancelToken: dioToken),
    cancelToken,
    (data) => _asObject(data, path),
  );

  @override
  Future<JsonObject> put(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  }) => _run(
    (dioToken) => _dio.put<Object?>(path, data: body, cancelToken: dioToken),
    cancelToken,
    (data) => _asObject(data, path),
  );

  @override
  Future<JsonObject> patch(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  }) => _run(
    (dioToken) => _dio.patch<Object?>(path, data: body, cancelToken: dioToken),
    cancelToken,
    (data) => _asObject(data, path),
  );

  @override
  Future<void> delete(String path, {CancellationToken? cancelToken}) => _run(
    (dioToken) => _dio.delete<Object?>(path, cancelToken: dioToken),
    cancelToken,
    (_) {},
  );

  Future<T> _run<T>(
    Future<Response<Object?>> Function(CancelToken? dioToken) request,
    CancellationToken? cancelToken,
    T Function(Object? data) decode,
  ) async {
    try {
      final response = await request(_bridge(cancelToken));
      return decode(response.data);
    } on DioException catch (error) {
      throw NetworkExceptionMapper.fromDio(error);
    }
  }

  /// Dio needs its own token per request. One is created here and cancelled
  /// as soon as the caller's token is, whether that already happened or
  /// happens while the request is in flight.
  static CancelToken? _bridge(CancellationToken? cancelToken) {
    if (cancelToken == null) return null;
    final dioToken = CancelToken();
    if (cancelToken.isCancelled) {
      dioToken.cancel();
    } else {
      unawaited(cancelToken.whenCancelled.then((_) => dioToken.cancel()));
    }
    return dioToken;
  }

  static JsonObject _asObject(Object? data, String path) {
    if (data is Map<String, Object?>) return data;
    if (data is Map) return data.map((k, v) => MapEntry(k.toString(), v));
    throw ResponseParsingException('Expected a JSON object from $path');
  }

  static List<JsonObject> _asList(Object? data, String path) {
    if (data is List) {
      return data.map((item) => _asObject(item, path)).toList(growable: false);
    }
    throw ResponseParsingException('Expected a JSON array from $path');
  }
}
