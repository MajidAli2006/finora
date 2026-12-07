import 'dart:io';

import 'package:dio/dio.dart';
import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final options = RequestOptions(path: '/accounts');
  DioException dioOf(
    DioExceptionType type, {
    Response<Object?>? response,
    Object? error,
  }) => DioException(
    requestOptions: options,
    type: type,
    response: response,
    error: error,
  );

  test('timeouts become ConnectionException', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect(
        NetworkExceptionMapper.fromDio(dioOf(type)),
        isA<ConnectionException>(),
      );
    }
  });

  test(
    'connection error without an offline signal is a ConnectionException',
    () {
      expect(
        NetworkExceptionMapper.fromDio(dioOf(DioExceptionType.connectionError)),
        isA<ConnectionException>(),
      );
    },
  );

  test('DNS failure is treated as offline', () {
    const socket = SocketException(
      'lookup',
      osError: OSError('nodename nor servname', 8),
    );
    expect(
      NetworkExceptionMapper.fromDio(
        dioOf(DioExceptionType.connectionError, error: socket),
      ),
      isA<OfflineException>(),
    );
  });

  test('bad response carries status, path and body', () {
    final response = Response<Object?>(
      requestOptions: options,
      statusCode: 404,
      data: {'error': 'missing'},
    );
    final mapped = NetworkExceptionMapper.fromDio(
      dioOf(DioExceptionType.badResponse, response: response),
    );
    expect(mapped, isA<HttpStatusException>());
    final http = mapped as HttpStatusException;
    expect(http.statusCode, 404);
    expect(http.path, '/accounts');
    expect(http.body, {'error': 'missing'});
    expect(http.isNotFound, isTrue);
  });

  test('cancel, bad certificate and unknown map to their own types', () {
    expect(
      NetworkExceptionMapper.fromDio(dioOf(DioExceptionType.cancel)),
      isA<RequestCancelledException>(),
    );
    expect(
      NetworkExceptionMapper.fromDio(dioOf(DioExceptionType.badCertificate)),
      isA<CertificateException>(),
    );
    expect(
      NetworkExceptionMapper.fromDio(dioOf(DioExceptionType.unknown)),
      isA<UnknownNetworkException>(),
    );
  });

  test('an unknown error wrapping a FormatException is a parsing error', () {
    expect(
      NetworkExceptionMapper.fromDio(
        dioOf(DioExceptionType.unknown, error: const FormatException('x')),
      ),
      isA<ResponseParsingException>(),
    );
  });

  group('toFailure', () {
    test('maps each transport error to the domain failure vocabulary', () {
      expect(const OfflineException().toFailure(), isA<OfflineFailure>());
      expect(const ConnectionException('x').toFailure(), isA<NetworkFailure>());
      expect(
        const HttpStatusException(statusCode: 401, path: '/').toFailure(),
        isA<UnauthorizedFailure>(),
      );
      expect(
        const HttpStatusException(statusCode: 404, path: '/').toFailure(),
        isA<NotFoundFailure>(),
      );
      final server = const HttpStatusException(
        statusCode: 503,
        path: '/',
      ).toFailure();
      expect(server, isA<ServerFailure>());
      expect((server as ServerFailure).statusCode, 503);
      expect(
        const RequestCancelledException().toFailure(),
        isA<CancelledFailure>(),
      );
      expect(
        const ResponseParsingException('x').toFailure(),
        isA<UnexpectedFailure>(),
      );
      expect(const CertificateException().toFailure(), isA<NetworkFailure>());
      expect(
        const UnknownNetworkException('x').toFailure(),
        isA<UnexpectedFailure>(),
      );
    });

    test('keeps the original exception as the failure cause', () {
      const original = OfflineException();
      expect(original.toFailure().cause, same(original));
    });
  });
}
