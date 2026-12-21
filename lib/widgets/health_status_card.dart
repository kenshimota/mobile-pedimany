import 'package:flutter/material.dart';

import '../core/api/api_exception.dart';
import '../core/api/health_service.dart';
import '../core/api/models/health_report.dart';
import '../core/state/async_state.dart';
import '../theme/brand_colors.dart';
import 'async_state_view.dart';

/// Tarjeta que consulta y muestra el estado del API y de PostgreSQL.
///
/// No bloquea la navegación: la consulta se ejecuta dentro de la tarjeta y
/// ofrece reintento sin exponer detalles internos.
class HealthStatusCard extends StatefulWidget {
  /// Verificador de salud inyectable; `null` muestra estado sin configurar.
  final HealthChecker? healthChecker;

  /// Crea la tarjeta de estado del API con el verificador indicado.
  const HealthStatusCard({super.key, this.healthChecker});

  /// Construye la tarjeta y ejecuta la primera verificación.
  @override
  State<HealthStatusCard> createState() => _HealthStatusCardState();
}

/// Estado interno de la tarjeta de salud con control de peticiones vigentes.
class _HealthStatusCardState extends State<HealthStatusCard> {
  AsyncState<HealthReport> _state = const AsyncLoading<HealthReport>();
  int _requestGeneration = 0;

  /// Inicia la consulta de salud cuando hay verificador configurado.
  @override
  void initState() {
    super.initState();
    if (widget.healthChecker != null) {
      _fetchHealth();
    }
  }

  /// Reinicia la consulta si cambia el verificador inyectado.
  @override
  void didUpdateWidget(covariant HealthStatusCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.healthChecker != widget.healthChecker) {
      _requestGeneration++;
      _state = const AsyncLoading<HealthReport>();
      if (widget.healthChecker != null) {
        _fetchHealth();
      }
    }
  }

  /// Marca estado de carga y consulta la salud del API.
  Future<void> _load() async {
    if (widget.healthChecker == null) {
      return;
    }
    setState(() {
      _state = const AsyncLoading<HealthReport>();
    });
    await _fetchHealth();
  }

  /// Consulta la salud y actualiza el estado si la petición sigue vigente.
  Future<void> _fetchHealth() async {
    final HealthChecker? checker = widget.healthChecker;
    if (checker == null) {
      return;
    }
    final int generation = ++_requestGeneration;
    AsyncState<HealthReport> nextState;
    try {
      final HealthReport report = await checker.check();
      nextState = report.isRecognized
          ? AsyncData<HealthReport>(report)
          : const AsyncError<HealthReport>(ApiInvalidResponseException());
    } on Object catch (error) {
      nextState = AsyncError<HealthReport>(error);
    }
    if (_isStale(generation)) {
      return;
    }
    setState(() {
      _state = nextState;
    });
  }

  /// Indica si una petición quedó obsoleta o el widget ya no está montado.
  bool _isStale(int generation) {
    return !mounted || generation != _requestGeneration;
  }

  /// Dibuja la sección con encabezado y contenido según disponibilidad.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.wifi_tethering_rounded,
                  color: BrandColors.blue,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Text(
                  'Estado del API',
                  style: textTheme.titleMedium?.copyWith(
                    color: BrandColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (widget.healthChecker == null)
              _buildNotConfigured(context)
            else
              AsyncStateView<HealthReport>(
                state: _state,
                onRetry: _load,
                loadingMessage: 'Verificando conexión con el API...',
                errorTitle: 'API no disponible',
                dataBuilder: _buildReport,
              ),
          ],
        ),
      ),
    );
  }

  /// Muestra un aviso cuando la URL del API no está configurada.
  Widget _buildNotConfigured(BuildContext context) {
    return Text(
      'La conexión con el API no está configurada en este entorno.',
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: BrandColors.textSecondary),
    );
  }

  /// Construye el contenido para un reporte de salud reconocido.
  Widget _buildReport(BuildContext context, HealthReport report) {
    if (report.isHealthy) {
      return _buildStatusRow(
        context,
        icon: Icons.check_circle_rounded,
        color: BrandColors.success,
        title: 'API disponible',
        detail: 'PostgreSQL conectado',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatusRow(
          context,
          icon: Icons.warning_amber_rounded,
          color: BrandColors.warning,
          title: 'API disponible',
          detail: 'PostgreSQL no disponible',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _load,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: const Text('Reintentar'),
        ),
      ],
    );
  }

  /// Dibuja una fila de estado con icono semántico, título y detalle.
  Widget _buildStatusRow(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String detail,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: textTheme.bodyMedium?.copyWith(
                  color: BrandColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
