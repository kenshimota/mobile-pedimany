import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_pedimany/core/api/api_client.dart';

import '../../helpers/api_test_helpers.dart';

/// Verifica URL base, headers y cuerpo JSON del cliente API.
void main() {
  test('construye URLs bajo /api/v1 y sanea query params', () async {
    late Uri captured;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        captured = request.url;
        return jsonResponse(200, <String, dynamic>{'ok': true});
      },
    );

    await client.getJson(
      'stores',
      queryParameters: <String, String>{
        'search': '  ana   maria  ',
        'empty': '   ',
      },
    );

    expect(captured.path, '/api/v1/stores');
    expect(captured.queryParameters['search'], 'ana maria');
    expect(captured.queryParameters.containsKey('empty'), isFalse);
  });

  test('adjunta token Bearer y serializa JSON camelCase en POST', () async {
    late http.Request captured;
    final ApiClient client = buildTestApiClient(
      tokenProvider: const StaticTokenProvider('token-123'),
      handler: (http.Request request) async {
        captured = request;
        return jsonResponse(201, <String, dynamic>{
          'appointmentId': 'apt-1',
          'clientName': 'Ana',
        });
      },
    );

    final Map<String, dynamic> response = await client.postJson(
      'appointments',
      body: <String, dynamic>{'storeId': 's-1', 'clientName': 'Ana'},
    );

    expect(captured.method, 'POST');
    expect(captured.url.path, '/api/v1/appointments');
    expect(headerValue(captured.headers, 'authorization'), 'Bearer token-123');
    expect(headerValue(captured.headers, 'accept'), 'application/json');
    expect(
      headerValue(captured.headers, 'content-type'),
      contains('application/json'),
    );
    expect(jsonDecode(captured.body), <String, dynamic>{
      'storeId': 's-1',
      'clientName': 'Ana',
    });
    expect(response['appointmentId'], 'apt-1');
  });

  test('omite Authorization cuando no hay token de sesión', () async {
    late http.Request captured;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        captured = request;
        return jsonResponse(200, <String, dynamic>{'ok': true});
      },
    );

    await client.getJson('health');

    expect(headerValue(captured.headers, 'authorization'), isNull);
    expect(headerValue(captured.headers, 'content-type'), isNull);
  });
}
