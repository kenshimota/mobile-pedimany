import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_pedimany/core/api/api_client.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';

import '../../helpers/api_test_helpers.dart';

/// Verifica timeouts y la ausencia de reintentos en operaciones POST.
void main() {
  test('aplica timeout y lo mapea a ApiTimeoutException', () async {
    final Completer<http.Response> pending = Completer<http.Response>();
    final ApiClient client = buildTestApiClient(
      readTimeout: const Duration(milliseconds: 25),
      handler: (http.Request request) => pending.future,
    );

    await expectLater(
      () => client.getJson('health'),
      throwsA(isA<ApiTimeoutException>()),
    );
  });

  test('POST no se reintenta cuando el API falla con 5xx', () async {
    int httpCalls = 0;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        httpCalls++;
        return jsonResponse(500, <String, dynamic>{'error': 'boom'});
      },
    );

    await expectLater(
      () => client.postJson('payments', body: <String, dynamic>{'amount': 1}),
      throwsA(isA<ApiServerException>()),
    );
    expect(httpCalls, 1);
  });

  test('POST no se reintenta cuando ocurre un error de red', () async {
    int networkCalls = 0;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        networkCalls++;
        throw http.ClientException('down');
      },
    );

    await expectLater(
      () => client.postJson('payments', body: <String, dynamic>{'amount': 1}),
      throwsA(isA<ApiNetworkException>()),
    );
    expect(networkCalls, 1);
  });
}
