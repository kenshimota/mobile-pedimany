import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_pedimany/config/app_config.dart';
import 'package:mobile_pedimany/core/api/api_client.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';
import 'package:mobile_pedimany/core/api/session_token_provider.dart';

import '../../helpers/api_test_helpers.dart';

/// Verifica validación de rutas, query params y tokens antes de llamar al API.
void main() {
  test('rechaza paths y query params no seguros sin llamar al API', () async {
    int calls = 0;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        calls++;
        return jsonResponse(200, <String, dynamic>{});
      },
    );

    for (final String path in <String>[
      '',
      '/health',
      '../admin',
      'health?token=1',
      'https://evil.test/health',
      'health//x',
      'health/../x',
      'health/',
    ]) {
      await expectLater(
        () => client.getJson(path),
        throwsA(isA<ArgumentError>()),
        reason: path,
      );
    }
    await expectLater(
      () => client.getJson(
        'health',
        queryParameters: <String, String>{'bad key': 'x'},
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(calls, 0);
  });

  test('rechaza token con saltos de línea antes de enviar', () async {
    int calls = 0;
    final ApiClient client = buildTestApiClient(
      tokenProvider: const StaticTokenProvider('abc\r\nX-Evil: 1'),
      handler: (http.Request request) async {
        calls++;
        return jsonResponse(200, <String, dynamic>{});
      },
    );

    await expectLater(
      () => client.getJson('health'),
      throwsA(isA<ApiUnauthorizedException>()),
    );
    expect(calls, 0);
  });

  test('respeta la base normalizada inyectada en la configuración', () {
    final AppConfig config = AppConfig.fromRaw(
      'https://api.example.test/api/v1/',
    );
    final MockClient mockClient = MockClient(
      (http.Request request) async => jsonResponse(200, <String, dynamic>{}),
    );
    final ApiClient client = ApiClient(
      config: config,
      httpClient: mockClient,
      tokenProvider: const NoSessionTokenProvider(),
    );
    expect(
      client.buildUri('clients/abc-1').toString(),
      'https://api.example.test/api/v1/clients/abc-1',
    );
    client.close();
  });
}
