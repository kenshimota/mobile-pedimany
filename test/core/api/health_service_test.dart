import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_pedimany/core/api/api_client.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';
import 'package:mobile_pedimany/core/api/health_service.dart';
import 'package:mobile_pedimany/core/api/models/health_report.dart';

import '../../helpers/api_test_helpers.dart';

/// Verifica el consumo de `GET /api/v1/health` y el parsing defensivo.
void main() {
  test('interpreta 200 con PostgreSQL conectado como saludable', () async {
    late Uri captured;
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        captured = request.url;
        return jsonResponse(200, <String, dynamic>{
          'status': 'ok',
          'database': 'connected',
        });
      },
    );

    final HealthReport report = await HealthService(client).check();

    expect(captured.path, '/api/v1/health');
    expect(report.isHealthy, isTrue);
    expect(report.isDegraded, isFalse);
    expect(report.status, ApiHealthStatus.ok);
    expect(report.database, DatabaseHealthStatus.connected);
  });

  test('interpreta 503 como API degradada por PostgreSQL caído', () async {
    final ApiClient client = buildTestApiClient(
      handler: (http.Request request) async {
        return jsonResponse(503, <String, dynamic>{
          'status': 'degraded',
          'database': 'disconnected',
        });
      },
    );

    final HealthReport report = await HealthService(client).check();

    expect(report.isHealthy, isFalse);
    expect(report.isDegraded, isTrue);
    expect(report.status, ApiHealthStatus.degraded);
    expect(report.database, DatabaseHealthStatus.disconnected);
  });

  test('tolera campos nulos o inesperados sin lanzar excepción', () async {
    for (final Object body in <Object>[
      <String, dynamic>{},
      <String, dynamic>{'status': null, 'database': 42},
      <String, dynamic>{'status': 'raro', 'database': 'otro'},
    ]) {
      final ApiClient client = buildTestApiClient(
        handler: (http.Request request) async => jsonResponse(200, body),
      );
      final HealthReport report = await HealthService(client).check();
      expect(report.isRecognized, isFalse, reason: '$body');
    }
  });

  test(
    'propaga errores de servidor distintos de 503 y errores de red',
    () async {
      final ApiClient serverErrorClient = buildTestApiClient(
        handler: (http.Request request) async {
          return jsonResponse(500, <String, dynamic>{'error': 'boom'});
        },
      );
      await expectLater(
        () => HealthService(serverErrorClient).check(),
        throwsA(isA<ApiServerException>()),
      );

      final ApiClient networkClient = buildTestApiClient(
        handler: (http.Request request) async {
          throw http.ClientException('offline');
        },
      );
      await expectLater(
        () => HealthService(networkClient).check(),
        throwsA(isA<ApiNetworkException>()),
      );
    },
  );
}
