import 'package:dio/dio.dart';
import 'package:finora_networking/src/client/network_config.dart';

/// Builds a configured [Dio]. Interceptor order matters and is the caller's
/// responsibility; the recommended order is correlation id, auth, retry,
/// logging (so logs show the final attempt with its headers).
Dio createDio(
  NetworkConfig config, {
  List<Interceptor> interceptors = const [],
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.sendTimeout,
      headers: {'Accept': 'application/json', ...config.defaultHeaders},
    ),
  );
  dio.interceptors.addAll(interceptors);
  return dio;
}
