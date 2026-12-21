import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_pedimany/config/app_config.dart';
import 'package:mobile_pedimany/core/api/api_client.dart';
import 'package:mobile_pedimany/core/api/session_token_provider.dart';

/// Proveedor de token estático para pruebas del cliente API.
class StaticTokenProvider implements SessionTokenProvider {
  /// Token que devuelve el proveedor; `null` simula ausencia de sesión.
  final String? token;

  /// Crea un proveedor que devuelve siempre [token].
  const StaticTokenProvider(this.token);

  /// Devuelve el token configurado sin tocar almacenamiento real.
  @override
  Future<String?> getToken() async => token;
}

/// Crea un parseador de peticiones HTTP para usar en [MockClient].
typedef RequestHandler = Future<http.Response> Function(http.Request request);

/// Construye un [ApiClient] de prueba con [MockClient] y timeouts cortos.
ApiClient buildTestApiClient({
  required RequestHandler handler,
  String baseUrl = 'https://api.example.test',
  SessionTokenProvider tokenProvider = const NoSessionTokenProvider(),
  Duration readTimeout = const Duration(seconds: 5),
}) {
  final AppConfig config = AppConfig.fromRaw(baseUrl, readTimeout: readTimeout);
  final MockClient client = MockClient(handler);
  return ApiClient(
    config: config,
    httpClient: client,
    tokenProvider: tokenProvider,
  );
}

/// Construye una respuesta JSON UTF-8 con el estado y cuerpo indicados.
http.Response jsonResponse(int statusCode, Object? body) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: <String, String>{
      'content-type': 'application/json; charset=utf-8',
    },
  );
}

/// Lee un encabezado HTTP sin depender de mayúsculas o minúsculas.
String? headerValue(Map<String, String> headers, String name) {
  final String target = name.toLowerCase();
  for (final MapEntry<String, String> entry in headers.entries) {
    if (entry.key.toLowerCase() == target) {
      return entry.value;
    }
  }
  return null;
}
