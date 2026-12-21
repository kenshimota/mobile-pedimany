import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/config/app_config.dart';

/// Verifica normalización, timeouts y lectura inyectable de la configuración.
void main() {
  test('normaliza barras finales y el sufijo /api/v1', () {
    final AppConfig root = AppConfig.fromRaw('https://API.Example.Test/');
    expect(root.apiBaseUri.toString(), 'https://api.example.test');

    final AppConfig versioned = AppConfig.fromRaw(
      'https://api.example.test/api/v1/',
    );
    expect(versioned.apiBaseUri.toString(), 'https://api.example.test');

    final AppConfig prefixed = AppConfig.fromRaw(
      'https://api.example.test/pedimany/api/v1',
    );
    expect(prefixed.apiBaseUri.toString(), 'https://api.example.test/pedimany');
  });

  test('aplica timeouts por defecto y rechaza valores no positivos', () {
    final AppConfig config = AppConfig.fromRaw('https://api.example.test');
    expect(config.connectTimeout, AppConfig.defaultConnectTimeout);
    expect(config.readTimeout, AppConfig.defaultReadTimeout);

    expect(
      () => AppConfig.fromRaw(
        'https://api.example.test',
        connectTimeout: Duration.zero,
      ),
      throwsA(isA<AppConfigException>()),
    );
    expect(
      () => AppConfig.fromRaw(
        'https://api.example.test',
        readTimeout: const Duration(seconds: -1),
      ),
      throwsA(isA<AppConfigException>()),
    );
  });

  test('permite inyectar la URL base sin leer el entorno de compilación', () {
    final AppConfig config = AppConfig.fromEnvironment(
      rawApiBaseUrl: 'https://api.example.test',
      connectTimeout: const Duration(seconds: 3),
      readTimeout: const Duration(seconds: 7),
    );
    expect(config.apiBaseUri.toString(), 'https://api.example.test');
    expect(config.connectTimeout, const Duration(seconds: 3));
    expect(config.readTimeout, const Duration(seconds: 7));
  });
}
