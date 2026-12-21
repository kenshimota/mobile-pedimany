/// Error de configuración de entorno con un mensaje seguro para la usuaria.
class AppConfigException implements Exception {
  /// Mensaje claro que explica cómo corregir la configuración del API.
  final String message;

  /// Crea una excepción de configuración con el [message] indicado.
  const AppConfigException(this.message);

  /// Devuelve el mensaje legible sin detalles internos.
  @override
  String toString() => message;
}

/// Configuración inmutable de la aplicación leída desde `--dart-define`.
class AppConfig {
  /// Nombre de la variable de entorno usada para la URL base del API.
  static const String apiBaseUrlDefine = 'API_BASE_URL';

  /// Tiempo máximo de conexión usado por el cliente HTTP.
  static const Duration defaultConnectTimeout = Duration(seconds: 10);

  /// Tiempo máximo de espera de una petición y lectura de respuesta.
  static const Duration defaultReadTimeout = Duration(seconds: 15);

  /// URI base validada del API, sin el sufijo `/api/v1`.
  final Uri apiBaseUri;

  /// Tiempo máximo para establecer la conexión con el API.
  final Duration connectTimeout;

  /// Tiempo máximo para completar una petición y leer su cuerpo.
  final Duration readTimeout;

  /// Crea una configuración ya validada desde las factories de la clase.
  const AppConfig._({
    required this.apiBaseUri,
    this.connectTimeout = defaultConnectTimeout,
    this.readTimeout = defaultReadTimeout,
  });

  /// Lee `API_BASE_URL` del entorno de compilación y valida la configuración.
  ///
  /// Permite inyectar [rawApiBaseUrl], [connectTimeout] y [readTimeout] en
  /// pruebas sin depender de valores reales de entorno.
  factory AppConfig.fromEnvironment({
    String? rawApiBaseUrl,
    Duration? connectTimeout,
    Duration? readTimeout,
  }) {
    final String raw =
        rawApiBaseUrl ?? const String.fromEnvironment(apiBaseUrlDefine);
    return AppConfig.fromRaw(
      raw,
      connectTimeout: connectTimeout,
      readTimeout: readTimeout,
    );
  }

  /// Valida una URL base sin procesar y construye la configuración.
  ///
  /// Lanza [AppConfigException] si la URL está vacía, no es HTTP(S), incluye
  /// credenciales, usa HTTP fuera de desarrollo local o contiene componentes
  /// inseguros como `..`, query o fragmento.
  factory AppConfig.fromRaw(
    String rawApiBaseUrl, {
    Duration? connectTimeout,
    Duration? readTimeout,
  }) {
    final String trimmed = rawApiBaseUrl.trim();
    if (trimmed.isEmpty) {
      throw const AppConfigException(
        'API_BASE_URL no está configurada. Inicia la app con '
        '--dart-define=API_BASE_URL=https://tu-api.example.com',
      );
    }
    final Uri? parsed = Uri.tryParse(trimmed);
    if (parsed == null ||
        !parsed.hasScheme ||
        parsed.host.isEmpty ||
        (parsed.scheme != 'http' && parsed.scheme != 'https')) {
      throw const AppConfigException(
        'API_BASE_URL no es una URL válida. Usa una URL completa como '
        'https://tu-api.example.com',
      );
    }
    _validateRawUrlPath(trimmed);
    _validateUriSafety(parsed);
    final Duration validatedConnect = _validateTimeout(
      connectTimeout ?? defaultConnectTimeout,
      fieldName: 'connectTimeout',
    );
    final Duration validatedRead = _validateTimeout(
      readTimeout ?? defaultReadTimeout,
      fieldName: 'readTimeout',
    );
    return AppConfig._(
      apiBaseUri: _normalizeBaseUri(parsed),
      connectTimeout: validatedConnect,
      readTimeout: validatedRead,
    );
  }

  /// Rechaza segmentos `.` o `..` y barras dobles antes de normalizar el URI.
  static void _validateRawUrlPath(String rawUrl) {
    final int schemeSeparator = rawUrl.indexOf('://');
    if (schemeSeparator < 0) {
      return;
    }
    final String authorityAndPath = rawUrl.substring(schemeSeparator + 3);
    final int pathStart = authorityAndPath.indexOf('/');
    if (pathStart < 0) {
      return;
    }
    final String rawPath = authorityAndPath.substring(pathStart);
    if (rawPath.contains('//')) {
      throw const AppConfigException(
        'API_BASE_URL contiene una ruta inválida.',
      );
    }
    for (final String segment in rawPath.split('/')) {
      if (segment.isEmpty) {
        continue;
      }
      String decoded;
      try {
        decoded = Uri.decodeComponent(segment);
      } on ArgumentError {
        throw const AppConfigException(
          'API_BASE_URL contiene una ruta inválida.',
        );
      } on FormatException {
        throw const AppConfigException(
          'API_BASE_URL contiene una ruta inválida.',
        );
      }
      if (decoded == '.' ||
          decoded == '..' ||
          decoded.contains('/') ||
          decoded.contains('\\') ||
          _containsControlCharacter(decoded)) {
        throw const AppConfigException(
          'API_BASE_URL contiene una ruta inválida.',
        );
      }
    }
  }

  /// Verifica credenciales, esquema seguro y componentes prohibidos del URI.
  static void _validateUriSafety(Uri parsed) {
    if (parsed.userInfo.isNotEmpty) {
      throw const AppConfigException(
        'API_BASE_URL no debe incluir credenciales: usuario, contraseña ni tokens.',
      );
    }
    if (parsed.hasQuery || parsed.hasFragment) {
      throw const AppConfigException(
        'API_BASE_URL no debe incluir parámetros de consulta ni fragmentos.',
      );
    }
    if (parsed.path.contains('//') ||
        parsed.pathSegments.any(
          (String segment) =>
              segment == '.' ||
              segment == '..' ||
              segment.contains('/') ||
              segment.contains('\\') ||
              _containsControlCharacter(segment),
        )) {
      throw const AppConfigException(
        'API_BASE_URL contiene una ruta inválida.',
      );
    }
    final String scheme = parsed.scheme.toLowerCase();
    if (scheme == 'http' && !_isLocalDevelopmentHost(parsed.host)) {
      throw const AppConfigException(
        'API_BASE_URL debe usar HTTPS. Solo se permite HTTP en localhost para '
        'desarrollo local.',
      );
    }
  }

  /// Indica si el host corresponde a un entorno local de desarrollo.
  static bool _isLocalDevelopmentHost(String host) {
    final String normalized = host.toLowerCase();
    return normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized == '10.0.2.2' ||
        normalized == '::1';
  }

  /// Rechaza caracteres de control dentro de segmentos de ruta.
  static bool _containsControlCharacter(String value) {
    for (final int rune in value.runes) {
      if (rune < 0x20 || rune == 0x7f) {
        return true;
      }
    }
    return false;
  }

  /// Normaliza la URL base quitando barras finales y el sufijo `/api/v1`.
  static Uri _normalizeBaseUri(Uri parsed) {
    String path = parsed.path;
    while (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    if (path.endsWith('/api/v1')) {
      path = path.substring(0, path.length - '/api/v1'.length);
      while (path.endsWith('/')) {
        path = path.substring(0, path.length - 1);
      }
    }
    final String scheme = parsed.scheme.toLowerCase();
    return Uri(
      scheme: scheme,
      host: parsed.host.toLowerCase(),
      port: parsed.hasPort ? parsed.port : null,
      path: path.isEmpty ? null : path,
    );
  }

  /// Valida que un timeout configurado sea estrictamente positivo.
  static Duration _validateTimeout(
    Duration value, {
    required String fieldName,
  }) {
    if (value <= Duration.zero) {
      throw AppConfigException('El $fieldName debe ser mayor que cero.');
    }
    return value;
  }
}
