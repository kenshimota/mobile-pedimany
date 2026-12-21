import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/api/health_service.dart';
import 'package:mobile_pedimany/core/api/models/health_report.dart';
import 'package:mobile_pedimany/widgets/health_status_card.dart';

/// Reporte saludable reutilizable en las pruebas de widgets de salud.
const HealthReport healthyHealthReport = HealthReport(
  status: ApiHealthStatus.ok,
  database: DatabaseHealthStatus.connected,
);

/// Monta [HealthStatusCard] en una aplicación mínima para pruebas.
Future<void> pumpHealthStatusCard(
  WidgetTester tester, {
  HealthChecker? healthChecker,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: HealthStatusCard(healthChecker: healthChecker)),
    ),
  );
}

/// Verificador de salud falso con función configurable por prueba.
class FakeHealthChecker implements HealthChecker {
  /// Función que produce el siguiente resultado o error de salud.
  final Future<HealthReport> Function() _handler;

  /// Número de veces que se invocó la verificación.
  int calls = 0;

  /// Crea el verificador falso con el [_handler] indicado.
  FakeHealthChecker(this._handler);

  /// Ejecuta el handler configurado y cuenta la llamada.
  @override
  Future<HealthReport> check() {
    calls++;
    return _handler();
  }
}
