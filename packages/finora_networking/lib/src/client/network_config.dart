import 'package:equatable/equatable.dart';

/// Transport settings for one API host.
final class NetworkConfig extends Equatable {
  const NetworkConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 20),
    this.sendTimeout = const Duration(seconds: 20),
    this.defaultHeaders = const {},
  });

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;

  /// Static headers such as `Accept` or an app-version header. Never put
  /// credentials here; the auth interceptor adds them per request.
  final Map<String, String> defaultHeaders;

  @override
  List<Object?> get props => [
    baseUrl,
    connectTimeout,
    receiveTimeout,
    sendTimeout,
    defaultHeaders,
  ];
}
