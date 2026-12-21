import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/api/models/health_report.dart';
import 'package:mobile_pedimany/widgets/health_status_card.dart';

import '../helpers/health_test_helpers.dart';

/// Verifica los estados de carga, éxito, degradado y sin configurar.
void main() {
  testWidgets('muestra carga y luego API y PostgreSQL disponibles', (
    WidgetTester tester,
  ) async {
    final Completer<HealthReport> completer = Completer<HealthReport>();
    final FakeHealthChecker checker = FakeHealthChecker(() => completer.future);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HealthStatusCard(healthChecker: checker)),
      ),
    );

    expect(find.text('Estado del API'), findsOneWidget);
    expect(find.text('Verificando conexión con el API...'), findsOneWidget);

    completer.complete(
      const HealthReport(
        status: ApiHealthStatus.ok,
        database: DatabaseHealthStatus.connected,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('API disponible'), findsOneWidget);
    expect(find.text('PostgreSQL conectado'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });

  testWidgets('muestra estado degradado cuando PostgreSQL no responde', (
    WidgetTester tester,
  ) async {
    final FakeHealthChecker checker = FakeHealthChecker(
      () async => const HealthReport.degraded(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HealthStatusCard(healthChecker: checker)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('API disponible'), findsOneWidget);
    expect(find.text('PostgreSQL no disponible'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('muestra aviso cuando el API no está configurado', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: HealthStatusCard())),
    );

    expect(find.textContaining('no está configurada'), findsOneWidget);
  });
}
