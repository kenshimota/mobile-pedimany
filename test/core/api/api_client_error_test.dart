import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_pedimany/core/api/api_client.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';

import '../../helpers/api_test_helpers.dart';

/// Verifica el mapeo de errores HTTP, JSON y red a errores de dominio.
void main() {
  test(
    'mapea códigos HTTP a errores de dominio sin filtrar detalles',
    () async {
      final Map<int, Matcher> expectations = <int, Matcher>{
        400: isA<ApiValidationException>(),
        422: isA<ApiValidationException>(),
        401: isA<ApiUnauthorizedException>(),
        403: isA<ApiForbiddenException>(),
        404: isA<ApiNotFoundException>(),
        409: isA<ApiConflictException>(),
        500: isA<ApiServerException>(),
        503: isA<ApiServerException>(),
        418: isA<ApiUnexpectedStatusException>(),
      };

      for (final MapEntry<int, Matcher> entry in expectations.entries) {
        final ApiClient client = buildTestApiClient(
          handler: (http.Request request) async {
            return jsonResponse(entry.key, <String, dynamic>{
              'error': <String, dynamic>{
                'code': 'INTERNAL_STACK',
                'message': 'stack trace secreto',
              },
            });
          },
        );

        await expectLater(
          () => client.getJson('health'),
          throwsA(
            allOf(
              entry.value,
              isA<ApiException>()
                  .having(
                    (ApiException error) => error.statusCode,
                    'statusCode',
                    entry.key,
                  )
                  .having(
                    (ApiException error) => error.userMessage,
                    'userMessage',
                    isNot(contains('secreto')),
                  )
                  .having(
                    (ApiException error) => error.toString(),
                    'toString',
                    isNot(contains('stack')),
                  ),
            ),
          ),
          reason: 'status ${entry.key}',
        );
      }
    },
  );

  test('mapea JSON inválido o no objeto a respuesta inválida', () async {
    for (final String body in <String>['no-json', '[]', '{"broken":']) {
      final ApiClient client = buildTestApiClient(
        handler: (http.Request request) async => http.Response(body, 200),
      );
      await expectLater(
        () => client.getJson('health'),
        throwsA(isA<ApiInvalidResponseException>()),
        reason: body,
      );
    }

    final ApiClient emptyClient = buildTestApiClient(
      handler: (http.Request request) async => http.Response('', 200),
    );
    expect(await emptyClient.getJson('health'), isEmpty);
  });

  test('mapea errores de red a ApiNetworkException seguro', () async {
    for (final Object failure in <Object>[
      const SocketException('connection refused'),
      http.ClientException('network down'),
    ]) {
      final ApiClient client = buildTestApiClient(
        handler: (http.Request request) async => throw failure,
      );
      await expectLater(
        () => client.getJson('health'),
        throwsA(
          isA<ApiNetworkException>().having(
            (ApiNetworkException error) => error.userMessage,
            'userMessage',
            isNot(contains('refused')),
          ),
        ),
      );
    }
  });
}
