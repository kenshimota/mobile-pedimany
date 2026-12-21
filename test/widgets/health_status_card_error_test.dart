import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';
import 'package:mobile_pedimany/core/api/models/health_report.dart';
import 'package:mobile_pedimany/widgets/health_status_card.dart';

import '../helpers/health_test_helpers.dart';

/// Verifica errores seguros, reintento y respuestas desconocidas de salud.
void main() {
  testWidgets('muestra error seguro y reintenta hasta recuperarse', (
    WidgetTester tester,
  ) async {
    bool shouldFail = true;
    final FakeHealthChecker checker = FakeHealthChecker(() async {
      if (shouldFail) {
        throw const ApiNetworkException();
      }
      return const HealthReport(
        status: ApiHealthStatus.ok,
        database: DatabaseHealthStatus.connected,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HealthStatusCard(healthChecker: checker)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('API no disponible'), findsOneWidget);
    expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(checker.calls, 2);
    expect(find.text('API disponible'), findsOneWidget);
    expect(find.text('PostgreSQL conectado'), findsOneWidget);
  });

  testWidgets('no expone detalles internos y trata respuesta desconocida', (
    WidgetTester tester,
  ) async {
    final FakeHealthChecker checker = FakeHealthChecker(() async {
      throw StateError('secret stack trace');
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HealthStatusCard(healthChecker: checker)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('secret'), findsNothing);
    expect(find.textContaining('Ocurrió un error inesperado'), findsOneWidget);

    final FakeHealthChecker unknownChecker = FakeHealthChecker(
      () async => const HealthReport(
        status: ApiHealthStatus.unknown,
        database: DatabaseHealthStatus.unknown,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HealthStatusCard(healthChecker: unknownChecker)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('respuesta inesperada'), findsOneWidget);
  });
}
