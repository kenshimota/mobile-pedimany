import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/validation/input_sanitizer.dart';

/// Verifica el saneamiento y la validación de entradas antes del API.
void main() {
  test('sanea texto de una línea quitando controles y espacios extra', () {
    expect(
      InputSanitizer.sanitizeSingleLine('  Ana\r\n\tMaría\x00  '),
      'Ana María',
    );
    expect(InputSanitizer.sanitizeSingleLine('   '), '');
    expect(InputSanitizer.sanitizeSingleLine('abcdef', maxLength: 3), 'abc');
  });

  test('sanea correo y teléfono conservando formato permitido', () {
    expect(
      InputSanitizer.sanitizeEmail('  Ana.Perez@Example.COM '),
      'ana.perez@example.com',
    );
    expect(
      InputSanitizer.sanitizePhone(' +52 (55) 1234-5678 ext 9 '),
      '+52 (55) 1234-5678 9',
    );
  });

  test('valida textos obligatorios con longitud mínima y máxima', () {
    expect(InputSanitizer.validateRequiredText('   '), isNotNull);
    expect(
      InputSanitizer.validateRequiredText('Ana', fieldName: 'El nombre'),
      isNull,
    );
    expect(
      InputSanitizer.validateRequiredText(
        'A',
        fieldName: 'El nombre',
        minLength: 2,
      ),
      contains('al menos 2'),
    );
    expect(
      InputSanitizer.validateRequiredText('nombre muy largo', maxLength: 5),
      isNull,
    );
  });

  test('valida correo electrónico después de sanear', () {
    expect(InputSanitizer.validateEmail(''), isNotNull);
    expect(InputSanitizer.validateEmail('correo-malo'), isNotNull);
    expect(InputSanitizer.validateEmail('ana@example.com'), isNull);
    expect(InputSanitizer.validateEmail(' ana@example.com '), isNull);
  });

  test('valida teléfono exigiendo entre 7 y 15 dígitos', () {
    expect(InputSanitizer.validatePhone(''), isNotNull);
    expect(InputSanitizer.validatePhone('123'), isNotNull);
    expect(InputSanitizer.validatePhone('+52 55 1234 5678'), isNull);
    expect(InputSanitizer.validatePhone('abcdef1234567'), isNotNull);
  });

  test('valida identificadores seguros para rutas', () {
    expect(InputSanitizer.isValidIdentifier('client-123_abc'), isTrue);
    expect(InputSanitizer.isValidIdentifier('../admin'), isFalse);
    expect(InputSanitizer.isValidIdentifier('con espacio'), isFalse);
    expect(InputSanitizer.isValidIdentifier(''), isFalse);

    expect(InputSanitizer.validateIdentifier(''), isNotNull);
    expect(InputSanitizer.validateIdentifier('abc-1'), isNull);
    expect(InputSanitizer.validateIdentifier('a/b'), isNotNull);
  });

  test('sanea query params y rechaza claves no permitidas', () {
    final Map<String, String> cleaned = InputSanitizer.sanitizeQueryParameters(
      <String, String>{'search': '  ana\tmaria ', 'empty': '  '},
    );
    expect(cleaned, <String, String>{'search': 'ana maria'});

    expect(
      () => InputSanitizer.sanitizeQueryParameters(<String, String>{
        'bad key': 'x',
      }),
      throwsA(isA<ArgumentError>()),
    );
  });
}
