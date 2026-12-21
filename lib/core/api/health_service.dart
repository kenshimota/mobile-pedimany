import 'api_client.dart';
import 'api_exception.dart';
import 'models/health_report.dart';

/// Contrato para consultar la salud del API y de PostgreSQL.
abstract interface class HealthChecker {
  /// Ejecuta la verificación de salud y devuelve el reporte tipificado.
  Future<HealthReport> check();
}

/// Servicio de salud respaldado por [ApiClient] sobre `/api/v1/health`.
class HealthService implements HealthChecker {
  final ApiClient _client;

  /// Crea el servicio de salud con el cliente API inyectado.
  HealthService(this._client);

  /// Consulta `GET /api/v1/health`.
  ///
  /// Un estado 503 se interpreta como API disponible con PostgreSQL
  /// desconectado; otros errores se propagan como [ApiException].
  @override
  Future<HealthReport> check() async {
    try {
      final Map<String, dynamic> json = await _client.getJson('health');
      return HealthReport.fromJson(json);
    } on ApiServerException catch (error) {
      if (error.statusCode == 503) {
        return const HealthReport.degraded();
      }
      rethrow;
    }
  }
}
