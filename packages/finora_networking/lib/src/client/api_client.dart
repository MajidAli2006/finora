import 'package:finora_core/finora_core.dart';

typedef JsonObject = Map<String, Object?>;

/// What a remote data source needs from HTTP: JSON in, JSON out, typed
/// exceptions, cancellation. Hides the client library so data sources can be
/// unit-tested with a fake instead of a mocked HTTP stack.
///
/// Cancellation arrives as the framework-neutral [CancellationToken] from
/// finora_core; implementations translate it to whatever their transport
/// understands.
abstract interface class ApiClient {
  Future<JsonObject> getObject(
    String path, {
    Map<String, Object?>? query,
    CancellationToken? cancelToken,
  });

  Future<List<JsonObject>> getList(
    String path, {
    Map<String, Object?>? query,
    CancellationToken? cancelToken,
  });

  Future<JsonObject> post(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  });

  Future<JsonObject> put(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  });

  Future<JsonObject> patch(
    String path, {
    Object? body,
    CancellationToken? cancelToken,
  });

  Future<void> delete(String path, {CancellationToken? cancelToken});
}
