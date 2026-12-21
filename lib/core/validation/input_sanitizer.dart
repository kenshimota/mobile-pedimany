/// Utilidades reutilizables para sanear y validar entradas antes del API.
abstract final class InputSanitizer {
  /// Patrón permitido para identificadores usados en rutas y claves.
  static final RegExp _identifierPattern = RegExp(
    r'^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$',
  );

  /// Patrón permitido para nombres de parámetros de consulta.
  static final RegExp _queryKeyPattern = RegExp(
    r'^[A-Za-z][A-Za-z0-9_]{0,63}$',
  );

  /// Patrón básico de correo electrónico para validación de formularios.
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Patrón permitido para teléfonos con dígitos y separadores comunes.
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\s().-]+$');

  /// Caracteres permitidos al sanear un teléfono.
  static final RegExp _phoneAllowedCharacter = RegExp(r'[0-9+\s().-]');

  /// Limpia una entrada de una línea: quita controles, colapsa espacios y
  /// recorta a [maxLength] caracteres sin partir caracteres Unicode.
  static String sanitizeSingleLine(String input, {int maxLength = 200}) {
    if (maxLength <= 0) {
      throw ArgumentError.value(maxLength, 'maxLength', 'Debe ser positivo.');
    }
    final StringBuffer buffer = StringBuffer();
    bool lastWasSpace = false;
    for (final int rune in input.runes) {
      final bool isWhitespace =
          rune == 0x20 ||
          rune == 0x09 ||
          rune == 0x0a ||
          rune == 0x0d ||
          rune == 0xa0;
      if (isWhitespace) {
        if (!lastWasSpace && buffer.isNotEmpty) {
          buffer.write(' ');
          lastWasSpace = true;
        }
        continue;
      }
      if (rune < 0x20 || rune == 0x7f) {
        continue;
      }
      final String character = String.fromCharCode(rune);
      if (buffer.length + character.length > maxLength) {
        break;
      }
      buffer.write(character);
      lastWasSpace = false;
    }
    return buffer.toString().trim();
  }

  /// Sanea un correo electrónico eliminando espacios y normalizando mayúsculas.
  static String sanitizeEmail(String input) {
    return sanitizeSingleLine(input, maxLength: 254).toLowerCase();
  }

  /// Sanea un teléfono conservando dígitos, prefijo y separadores permitidos.
  static String sanitizePhone(String input) {
    return _sanitizePhoneValue(sanitizeSingleLine(input, maxLength: 25));
  }

  /// Filtra un teléfono ya normalizado y vuelve a normalizar espacios.
  static String _sanitizePhoneValue(String cleaned) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in cleaned.runes) {
      final String character = String.fromCharCode(rune);
      if (_phoneAllowedCharacter.hasMatch(character)) {
        buffer.write(character);
      }
    }
    return sanitizeSingleLine(buffer.toString(), maxLength: 25);
  }

  /// Indica si [value] es un identificador seguro para rutas o claves.
  static bool isValidIdentifier(String value) {
    return _identifierPattern.hasMatch(value);
  }

  /// Valida y sanea un texto obligatorio de formulario.
  ///
  /// Devuelve un mensaje en español o `null` cuando es válido.
  static String? validateRequiredText(
    String? value, {
    String fieldName = 'Este campo',
    int minLength = 1,
    int maxLength = 200,
  }) {
    final String sanitized = sanitizeSingleLine(
      value ?? '',
      maxLength: maxLength,
    );
    if (sanitized.isEmpty) {
      return '$fieldName es obligatorio.';
    }
    if (sanitized.length < minLength) {
      return '$fieldName debe tener al menos $minLength caracteres.';
    }
    return null;
  }

  /// Valida un correo electrónico después de sanearlo.
  ///
  /// Devuelve un mensaje en español o `null` cuando es válido.
  static String? validateEmail(
    String? value, {
    String fieldName = 'El correo',
  }) {
    final String sanitized = sanitizeEmail(value ?? '');
    if (sanitized.isEmpty) {
      return '$fieldName es obligatorio.';
    }
    if (sanitized.length > 254 || !_emailPattern.hasMatch(sanitized)) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  /// Valida un teléfono después de sanearlo.
  ///
  /// Devuelve un mensaje en español o `null` cuando es válido.
  static String? validatePhone(
    String? value, {
    String fieldName = 'El teléfono',
  }) {
    final String cleaned = sanitizeSingleLine(value ?? '', maxLength: 25);
    final String sanitized = _sanitizePhoneValue(cleaned);
    if (sanitized.isEmpty) {
      return '$fieldName es obligatorio.';
    }
    final int digitCount = sanitized.replaceAll(RegExp(r'[^0-9]'), '').length;
    if (!_phonePattern.hasMatch(cleaned) || digitCount < 7 || digitCount > 15) {
      return 'Ingresa un teléfono válido.';
    }
    return null;
  }

  /// Valida un identificador seguro para rutas o parámetros.
  ///
  /// Devuelve un mensaje en español o `null` cuando es válido.
  static String? validateIdentifier(
    String? value, {
    String fieldName = 'El identificador',
  }) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return '$fieldName es obligatorio.';
    }
    if (!_identifierPattern.hasMatch(trimmed)) {
      return '$fieldName contiene caracteres no permitidos.';
    }
    return null;
  }

  /// Sanea parámetros de consulta y rechaza claves no seguras.
  ///
  /// Las claves deben usar letras, números y guion bajo; los valores se limpian
  /// como texto de una línea. Los valores vacíos se omiten.
  static Map<String, String> sanitizeQueryParameters(Map<String, String> raw) {
    final Map<String, String> sanitized = <String, String>{};
    raw.forEach((String key, String value) {
      final String trimmedKey = key.trim();
      if (!_queryKeyPattern.hasMatch(trimmedKey)) {
        throw ArgumentError.value(
          key,
          'queryParameters',
          'La clave de consulta no es válida.',
        );
      }
      final String cleanedValue = sanitizeSingleLine(value, maxLength: 200);
      if (cleanedValue.isNotEmpty) {
        sanitized[trimmedKey] = cleanedValue;
      }
    });
    return Map<String, String>.unmodifiable(sanitized);
  }
}
