import 'package:flutter/material.dart';

import '../core/state/async_state.dart';
import '../theme/brand_colors.dart';

/// Vista reutilizable para estados de carga, datos, vacío y error con reintento.
class AsyncStateView<T> extends StatelessWidget {
  /// Estado asíncrono que se debe representar.
  final AsyncState<T> state;

  /// Construye el contenido cuando hay datos disponibles.
  final Widget Function(BuildContext context, T data) dataBuilder;

  /// Acción opcional para reintentar una carga fallida.
  final VoidCallback? onRetry;

  /// Mensaje mostrado mientras la carga está en curso.
  final String loadingMessage;

  /// Mensaje mostrado cuando el estado está vacío.
  final String emptyMessage;

  /// Título seguro mostrado cuando ocurre un error.
  final String errorTitle;

  /// Crea la vista de estados con textos configurables.
  const AsyncStateView({
    super.key,
    required this.state,
    required this.dataBuilder,
    this.onRetry,
    this.loadingMessage = 'Cargando...',
    this.emptyMessage = 'No hay información para mostrar.',
    this.errorTitle = 'No se pudo completar la carga',
  });

  /// Dibuja la representación correspondiente al estado actual.
  @override
  Widget build(BuildContext context) {
    return switch (state) {
      AsyncLoading<T>() => _buildLoading(context),
      AsyncData<T>(:final T data) => dataBuilder(context, data),
      AsyncEmpty<T>(:final String? message) => _buildEmpty(
        context,
        message ?? emptyMessage,
      ),
      AsyncError<T>(:final Object error, :final String? message) => _buildError(
        context,
        safeErrorMessageFor(error, override: message),
      ),
    };
  }

  /// Muestra un indicador de progreso con el mensaje de carga.
  Widget _buildLoading(BuildContext context) {
    return _buildInlineMessage(
      context,
      leading: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      gap: 12,
      message: loadingMessage,
    );
  }

  /// Muestra el estado vacío con icono y mensaje seguro.
  Widget _buildEmpty(BuildContext context, String message) {
    return _buildInlineMessage(
      context,
      leading: const Icon(
        Icons.inbox_outlined,
        color: BrandColors.textSecondary,
        size: 22,
      ),
      message: message,
    );
  }

  /// Dibuja un mensaje secundario en línea junto a un icono o indicador.
  Widget _buildInlineMessage(
    BuildContext context, {
    required Widget leading,
    required String message,
    double gap = 10,
  }) {
    return Row(
      children: [
        leading,
        SizedBox(width: gap),
        Expanded(
          child: Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: BrandColors.textSecondary),
          ),
        ),
      ],
    );
  }

  /// Muestra el error de forma segura con la acción de reintento opcional.
  Widget _buildError(BuildContext context, String message) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: BrandColors.error,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    errorTitle,
                    style: textTheme.titleSmall?.copyWith(
                      color: BrandColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: textTheme.bodyMedium?.copyWith(
                      color: BrandColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Text('Reintentar'),
          ),
        ],
      ],
    );
  }
}
