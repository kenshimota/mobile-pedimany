import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/config/app_config.dart';

/// Verifica rechazos de configuración inválida o insegura del API.
void main() {
  test('falla con mensaje claro cuando API_BASE_URL está ausente', () {
    expect(
      () => AppConfig.fromRaw('   '),
      throwsA(
        isA<AppConfigException>().having(
          (AppConfigException error) => error.message,
          'message',
          allOf(contains('API_BASE_URL'), contains('--dart-define')),
        ),
      ),
    );
  });

  test('rechaza URLs vacías, sin host o con esquema no permitido', () {
    for (final String raw in <String>[
      'no-es-url',
      'https://',
      'ftp://api.example.test',
      'file:///tmp/api',
    ]) {
      expect(
        () => AppConfig.fromRaw(raw),
        throwsA(isA<AppConfigException>()),
        reason: raw,
      );
    }
  });

  test('rechaza credenciales y no las expone en el mensaje', () {
    expect(
      () => AppConfig.fromRaw('https://usuario:secreto@api.example.test'),
      throwsA(
        isA<AppConfigException>()
            .having(
              (AppConfigException error) => error.message,
              'message',
              contains('credenciales'),
            )
            .having(
              (AppConfigException error) => error.message,
              'sin secreto',
              isNot(contains('secreto')),
            ),
      ),
    );
  });

  test('rechaza query, fragmento y rutas con segmentos inseguros', () {
    for (final String raw in <String>[
      'https://api.example.test?token=abc',
      'https://api.example.test/#fragmento',
      'https://api.example.test/api/../admin',
      'https://api.example.test//doble',
    ]) {
      expect(
        () => AppConfig.fromRaw(raw),
        throwsA(isA<AppConfigException>()),
        reason: raw,
      );
    }
  });

  test('exige HTTPS fuera de hosts locales de desarrollo', () {
    expect(
      () => AppConfig.fromRaw('http://api.example.test'),
      throwsA(
        isA<AppConfigException>().having(
          (AppConfigException error) => error.message,
          'message',
          contains('HTTPS'),
        ),
      ),
    );
    for (final String raw in <String>[
      'http://localhost:3000',
      'http://127.0.0.1:3000',
      'http://10.0.2.2:3000',
    ]) {
      final AppConfig config = AppConfig.fromRaw(raw);
      expect(config.apiBaseUri.scheme, 'http', reason: raw);
    }
  });
}
