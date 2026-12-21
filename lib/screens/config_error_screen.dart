import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Pantalla mostrada cuando la configuración de entorno del API es inválida.
class ConfigErrorScreen extends StatelessWidget {
  /// Mensaje seguro que explica cómo corregir la configuración.
  final String message;

  /// Crea la pantalla de error de configuración con el [message] indicado.
  const ConfigErrorScreen({super.key, required this.message});

  /// Dibuja el aviso de configuración sin exponer valores sensibles.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.settings_ethernet_rounded,
                        color: BrandColors.error,
                        size: 32,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Configuración del API',
                        style: textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        style: textTheme.bodyMedium?.copyWith(
                          color: BrandColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
