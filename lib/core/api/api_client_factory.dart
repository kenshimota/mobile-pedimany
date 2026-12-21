import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Crea el cliente HTTP de producción con timeout de conexión configurado.
///
/// Usa validación normal de certificados y no desactiva HTTPS.
http.Client createDefaultHttpClient({required Duration connectTimeout}) {
  final HttpClient ioClient = HttpClient()..connectionTimeout = connectTimeout;
  return IOClient(ioClient);
}
