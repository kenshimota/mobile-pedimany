import 'package:mobile_pedimany/core/api/health_service.dart';
import 'package:mobile_pedimany/core/api/models/health_report.dart';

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
