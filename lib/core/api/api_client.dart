import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../validation/input_sanitizer.dart';
import 'api_exception.dart';
import 'json_utils.dart';
import 'session_token_provider.dart';

/// Cliente HTTP centralizado que consume el API bajo `/api/v1`.
///
/// Construye URLs seguras, adjunta el token de sesión mediante un
/// [SessionTokenProvider], serializa JSON camelCase, aplica timeout y traduce
/// fallas HTTP y de red a [ApiException]. No reintenta peticiones `POST`.
class ApiClient {
  /// Segmentos fijos de versión agregados a toda ruta relativa.
  static const List<String> versionSegments = <String>['api', 'v1'];

  /// Patrón que detecta espacios o controles dentro del token de sesión.
  static final RegExp _whitespacePattern = RegExp(r'\s');

  /// URI base validada del API, sin `/api/v1`.
  final Uri baseUri;

  /// Tiempo máximo de espera de cada petición y lectura de respuesta.
  final Duration requestTimeout;

  final http.Client _httpClient;
  final SessionTokenProvider _tokenProvider;

  /// Crea el cliente con su URL base, transporte HTTP y proveedor de token.
  ApiClient({
    required AppConfig config,
    required http.Client httpClient,
    required SessionTokenProvider tokenProvider,
  }) : this._(
         baseUri: config.apiBaseUri,
         requestTimeout: config.readTimeout,
         httpClient: httpClient,
         tokenProvider: tokenProvider,
       );

  /// Constructor interno que separa la configuración del transporte.
  ApiClient._({
    required this.baseUri,
    required this.requestTimeout,
    required http.Client httpClient,
    required SessionTokenProvider tokenProvider,
  }) : _httpClient = httpClient,
       _tokenProvider = tokenProvider;

  /// Ejecuta `GET` sobre una ruta relativa y devuelve un objeto JSON.
  Future<JsonMap> getJson(
    String relativePath, {
    Map<String, String>? queryParameters,
  }) {
    return _sendJson(
      method: 'GET',
      relativePath: relativePath,
      queryParameters: queryParameters,
    );
  }

  /// Ejecuta `POST` una sola vez y devuelve el objeto JSON de respuesta.
  ///
  /// No aplica reintentos automáticos para no duplicar operaciones no
  /// idempotentes como cobros o aprobaciones.
  Future<JsonMap> postJson(
    String relativePath, {
    Object? body,
    Map<String, String>? queryParameters,
  }) {
    return _sendJson(
      method: 'POST',
      relativePath: relativePath,
      queryParameters: queryParameters,
      body: body,
    );
  }

  /// Libera el transporte HTTP subyacente.
  void close() {
    _httpClient.close();
  }

  /// Construye, envía y decodifica una solicitud JSON bajo `/api/v1`.
  Future<JsonMap> _sendJson({
    required String method,
    required String relativePath,
    Map<String, String>? queryParameters,
    Object? body,
  }) async {
    final http.Request request = await _buildRequest(
      method: method,
      relativePath: relativePath,
      queryParameters: queryParameters,
      body: body,
    );
    final http.StreamedResponse response = await _guardedRequest(
      () => _httpClient.send(request),
    );
    final List<int> bytes = await _guardedRequest(
      () => response.stream.toBytes(),
    );
    return _decodeResponse(response.statusCode, bytes);
  }

  /// Construye la petición HTTP con URL segura, headers y cuerpo JSON.
  Future<http.Request> _buildRequest({
    required String method,
    required String relativePath,
    Map<String, String>? queryParameters,
    Object? body,
  }) async {
    final Uri uri = buildUri(relativePath, queryParameters: queryParameters);
    final Map<String, String> headers = await _buildHeaders(
      hasBody: body != null,
    );
    final http.Request request = http.Request(method, uri)
      ..headers.addAll(headers);
    if (body != null) {
      request.body = _encodeBody(body);
    }
    return request;
  }

  /// Traduce el código HTTP y el cuerpo recibido al objeto JSON esperado.
  JsonMap _decodeResponse(int status, List<int> bytes) {
    if (status < 200 || status >= 300) {
      throw _mapStatus(status);
    }
    if (bytes.isEmpty) {
      return <String, dynamic>{};
    }
    final JsonMap? decoded = tryDecodeJsonObject(bytes);
    if (decoded == null) {
      throw const ApiInvalidResponseException();
    }
    return decoded;
  }

  /// Ejecuta una operación HTTP aplicando timeout y mapeo de errores de red.
  Future<T> _guardedRequest<T>(Future<T> Function() operation) async {
    try {
      return await operation().timeout(requestTimeout);
    } on TimeoutException {
      throw const ApiTimeoutException();
    } on ApiException {
      rethrow;
    } on IOException {
      throw const ApiNetworkException();
    } on http.ClientException {
      throw const ApiNetworkException();
    }
  }

  /// Serializa el cuerpo como JSON rechazando objetos no soportados.
  String _encodeBody(Object body) {
    try {
      return jsonEncode(body);
    } on JsonUnsupportedObjectError {
      throw ArgumentError('El cuerpo de la petición no es JSON válido.');
    }
  }

  /// Construye el encabezado JSON y el token Bearer cuando existe sesión.
  Future<Map<String, String>> _buildHeaders({required bool hasBody}) async {
    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
    };
    if (hasBody) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }
    final String? token = await _readSessionToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Devuelve el token de sesión limpio o `null` si no hay uno válido.
  Future<String?> _readSessionToken() async {
    final String? token = (await _tokenProvider.getToken())?.trim();
    if (token == null || token.isEmpty) {
      return null;
    }
    if (_whitespacePattern.hasMatch(token)) {
      throw const ApiUnauthorizedException();
    }
    return token;
  }

  /// Construye una URI segura bajo `/api/v1` validando ruta y query params.
  Uri buildUri(String relativePath, {Map<String, String>? queryParameters}) {
    final List<String> segments = _validateRelativePath(relativePath);
    final List<String> baseSegments = baseUri.pathSegments
        .where((String segment) => segment.isNotEmpty)
        .toList();
    final Map<String, String>? sanitizedQuery = queryParameters == null
        ? null
        : InputSanitizer.sanitizeQueryParameters(queryParameters);
    return Uri(
      scheme: baseUri.scheme,
      host: baseUri.host,
      port: baseUri.hasPort ? baseUri.port : null,
      pathSegments: <String>[...baseSegments, ...versionSegments, ...segments],
      queryParameters: sanitizedQuery == null || sanitizedQuery.isEmpty
          ? null
          : sanitizedQuery,
    );
  }

  /// Valida que la ruta relativa no inyecte hosts, consultas ni segmentos
  /// peligrosos y devuelve sus segmentos seguros.
  List<String> _validateRelativePath(String relativePath) {
    final String trimmed = relativePath.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('/') ||
        trimmed.endsWith('/') ||
        trimmed.contains('://') ||
        trimmed.contains('?') ||
        trimmed.contains('#') ||
        trimmed.contains('\\') ||
        trimmed.contains('//')) {
      throw ArgumentError.value(relativePath, 'relativePath', 'Ruta inválida.');
    }
    final List<String> segments = trimmed.split('/');
    for (final String segment in segments) {
      if (!InputSanitizer.isValidIdentifier(segment)) {
        throw ArgumentError.value(
          relativePath,
          'relativePath',
          'La ruta contiene un segmento no permitido.',
        );
      }
    }
    return segments;
  }

  /// Traduce un código HTTP de error a un [ApiException] tipificado.
  ApiException _mapStatus(int status) {
    return switch (status) {
      400 || 422 => ApiValidationException(statusCode: status),
      401 => ApiUnauthorizedException(statusCode: status),
      403 => ApiForbiddenException(statusCode: status),
      404 => ApiNotFoundException(statusCode: status),
      409 => ApiConflictException(statusCode: status),
      >= 500 && <= 599 => ApiServerException(statusCode: status),
      _ => ApiUnexpectedStatusException(statusCode: status),
    };
  }
}
