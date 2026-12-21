import 'dart:convert';

/// Mapa JSON con claves de texto y valores dinámicos.
typedef JsonMap = Map<String, dynamic>;

/// Decodifica bytes UTF-8 como un objeto JSON o devuelve `null` si es inválido.
JsonMap? tryDecodeJsonObject(List<int> bytes) {
  try {
    final String decoded = utf8.decode(bytes);
    if (decoded.trim().isEmpty) {
      return null;
    }
    final Object? value = jsonDecode(decoded);
    if (value is Map<String, dynamic>) {
      return value;
    }
    return null;
  } on FormatException {
    return null;
  }
}

/// Lee una cadena no vacía de [json] sin fallar ante tipos inesperados.
String? jsonString(JsonMap json, String key, {int maxLength = 200}) {
  final Object? value = json[key];
  if (value is! String) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed.length <= maxLength
      ? trimmed
      : trimmed.substring(0, maxLength);
}

/// Lee un booleano de [json] y devuelve `null` si falta o es de otro tipo.
bool? jsonBool(JsonMap json, String key) {
  final Object? value = json[key];
  return value is bool ? value : null;
}

/// Lee un entero de [json] y devuelve `null` si falta o es de otro tipo.
int? jsonInt(JsonMap json, String key) {
  final Object? value = json[key];
  return value is int ? value : null;
}

/// Lee un objeto JSON anidado y devuelve `null` si es nulo o inesperado.
JsonMap? jsonObject(JsonMap json, String key) {
  final Object? value = json[key];
  if (value is Map<String, dynamic>) {
    return value;
  }
  return null;
}

/// Lee una lista de [json] y devuelve una lista vacía si es inválida.
List<Object?> jsonList(JsonMap json, String key) {
  final Object? value = json[key];
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return value.cast<Object?>();
  }
  return const <Object?>[];
}
