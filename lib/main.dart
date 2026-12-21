import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'core/api/api_client.dart';
import 'core/api/api_client_factory.dart';
import 'core/api/health_service.dart';
import 'core/api/session_token_provider.dart';
import 'screens/config_error_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Punto de entrada de la aplicación móvil de Pedimany.
void main() {
  try {
    final AppConfig config = AppConfig.fromEnvironment();
    final ApiClient apiClient = ApiClient(
      config: config,
      httpClient: createDefaultHttpClient(
        connectTimeout: config.connectTimeout,
      ),
      tokenProvider: const NoSessionTokenProvider(),
    );
    runApp(PedimanyApp(healthChecker: HealthService(apiClient)));
  } on AppConfigException catch (error) {
    runApp(PedimanyConfigErrorApp(message: error.message));
  }
}

/// Aplicación raíz para la administración de tiendas de manicura.
class PedimanyApp extends StatelessWidget {
  /// Verificador de salud del API inyectable para pruebas y entorno real.
  final HealthChecker? healthChecker;

  /// Crea la aplicación raíz de Pedimany.
  const PedimanyApp({super.key, this.healthChecker});

  /// Construye la aplicación con el tema de marca y la pantalla inicial.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pedimany',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: HomeScreen(healthChecker: healthChecker),
    );
  }
}

/// Aplicación que muestra un aviso claro cuando falta configurar el API.
class PedimanyConfigErrorApp extends StatelessWidget {
  /// Mensaje seguro de configuración que se muestra en pantalla.
  final String message;

  /// Crea la aplicación de error de configuración.
  const PedimanyConfigErrorApp({super.key, required this.message});

  /// Construye la aplicación con el tema de marca y el aviso de configuración.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pedimany',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ConfigErrorScreen(message: message),
    );
  }
}
