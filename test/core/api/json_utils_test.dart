import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/api/json_utils.dart';

/// Verifica las utilidades de parsing defensivo de JSON.
void main() {
  test('decodifica solo objetos JSON válidos en UTF-8', () {
    final JsonMap? decoded = tryDecodeJsonObject(
      utf8.encode('{"clientName":"Ana"}'),
    );
    expect(decoded, <String, dynamic>{'clientName': 'Ana'});

    expect(tryDecodeJsonObject(utf8.encode('[]')), isNull);
    expect(tryDecodeJsonObject(utf8.encode('{malo')), isNull);
    expect(tryDecodeJsonObject(<int>[]), isNull);
    expect(tryDecodeJsonObject(<int>[0xff, 0xfe]), isNull);
  });

  test('lee campos con tipos inesperados devolviendo valores seguros', () {
    final JsonMap json = <String, dynamic>{
      'name': '  Ana  ',
      'age': 42,
      'active': true,
      'nested': <String, dynamic>{'id': 1},
      'list': <Object?>[1, 'dos'],
      'deepList': <dynamic>[3],
      'nullValue': null,
    };

    expect(jsonString(json, 'name'), 'Ana');
    expect(jsonString(json, 'age'), isNull);
    expect(jsonString(json, 'missing'), isNull);
    expect(jsonInt(json, 'age'), 42);
    expect(jsonInt(json, 'name'), isNull);
    expect(jsonInt(json, 'nested'), isNull);
    expect(jsonBool(json, 'active'), isTrue);
    expect(jsonBool(json, 'name'), isNull);
    expect(jsonObject(json, 'nested')?['id'], 1);
    expect(jsonObject(json, 'name'), isNull);
    expect(jsonList(json, 'list'), <Object?>[1, 'dos']);
    expect(jsonList(json, 'deepList'), <Object?>[3]);
    expect(jsonList(json, 'name'), isEmpty);
  });

  test('recorta cadenas largas al límite configurado', () {
    final JsonMap json = <String, dynamic>{'text': 'abcdef'};
    expect(jsonString(json, 'text', maxLength: 3), 'abc');
  });
}
