import 'package:finora_core/finora_core.dart';
import 'package:finora_networking/finora_networking.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_adapter.dart';

void main() {
  test('every request carries a fresh correlation id header', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(200, {}),
      const ScriptedResponse(200, {}),
    ]);
    final dio = dioWith(
      adapter,
      interceptors: [
        CorrelationIdInterceptor(
          idGenerator: SequentialIdGenerator(prefix: 'cid'),
        ),
      ],
    );
    await dio.get<Object?>('/a');
    await dio.get<Object?>('/b');
    expect(
      adapter.requests.map(
        (r) => r.headers[CorrelationIdInterceptor.headerName],
      ),
      ['cid-1', 'cid-2'],
    );
  });

  test('a retried request keeps its original correlation id', () async {
    final adapter = ScriptedAdapter([
      const ScriptedResponse(503),
      const ScriptedResponse(200, {}),
    ]);
    final dio = dioWith(adapter);
    dio.interceptors.addAll([
      CorrelationIdInterceptor(
        idGenerator: SequentialIdGenerator(prefix: 'cid'),
      ),
      RetryInterceptor(dio: dio, wait: (_) async {}),
    ]);
    await dio.get<Object?>('/a');
    expect(
      adapter.requests.map(
        (r) => r.headers[CorrelationIdInterceptor.headerName],
      ),
      ['cid-1', 'cid-1'],
    );
  });
}
