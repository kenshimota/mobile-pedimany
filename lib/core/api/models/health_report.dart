import '../json_utils.dart';

/// Estado general reportado por el endpoint de salud del API.
enum ApiHealthStatus {
  /// El API responde correctamente.
  ok,

  /// El API responde pero alguna dependencia está degradada.
  degraded,

  /// El API devolvió un estado ausente o desconocido.
  unknown,
}

/// Estado de conexión de PostgreSQL reportado por el endpoint de salud.
enum DatabaseHealthStatus {
  /// PostgreSQL está conectado.
  connected,

  /// PostgreSQL no está disponible.
  disconnected,

  /// El API no informó un estado reconocible de la base de datos.
  unknown,
}

/// Modelo tipado de la respuesta de `GET /api/v1/health`.
class HealthReport {
  /// Estado general del API.
  final ApiHealthStatus status;

  /// Estado de conexión de PostgreSQL.
  final DatabaseHealthStatus database;

  /// Crea un reporte de salud con los estados indicados.
  const HealthReport({required this.status, required this.database});

  /// Crea un reporte degradado cuando el API responde 503.
  const HealthReport.degraded()
    : status = ApiHealthStatus.degraded,
      database = DatabaseHealthStatus.disconnected;

  /// Construye un reporte desde JSON tolerando campos nulos o inesperados.
  factory HealthReport.fromJson(JsonMap json) {
    final String? rawStatus = jsonString(json, 'status')?.toLowerCase();
    final String? rawDatabase = jsonString(json, 'database')?.toLowerCase();
    return HealthReport(
      status: switch (rawStatus) {
        'ok' => ApiHealthStatus.ok,
        'degraded' => ApiHealthStatus.degraded,
        _ => ApiHealthStatus.unknown,
      },
      database: switch (rawDatabase) {
        'connected' => DatabaseHealthStatus.connected,
        'disconnected' => DatabaseHealthStatus.disconnected,
        _ => DatabaseHealthStatus.unknown,
      },
    );
  }

  /// Indica si el API y PostgreSQL están disponibles.
  bool get isHealthy =>
      status == ApiHealthStatus.ok &&
      database == DatabaseHealthStatus.connected;

  /// Indica si el API está degradado por PostgreSQL no disponible.
  bool get isDegraded =>
      status == ApiHealthStatus.degraded ||
      database == DatabaseHealthStatus.disconnected;

  /// Indica si la respuesta contiene estados reconocibles.
  bool get isRecognized =>
      status != ApiHealthStatus.unknown &&
      database != DatabaseHealthStatus.unknown;
}
