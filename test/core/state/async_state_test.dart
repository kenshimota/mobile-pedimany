import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/core/api/api_exception.dart';
import 'package:mobile_pedimany/core/state/async_state.dart';
import 'package:mobile_pedimany/widgets/async_state_view.dart';

/// Verifica las utilidades reutilizables de estados asíncronos y su vista.
void main() {
  test('safeErrorMessageFor prioriza override y usa mensajes seguros', () {
    expect(
      safeErrorMessageFor(StateError('stack trace'), override: ' Mensaje '),
      'Mensaje',
    );
    expect(
      safeErrorMessageFor(const ApiTimeoutException()),
      contains('tardó demasiado'),
    );
    expect(
      safeErrorMessageFor(StateError('detalle interno')),
      isNot(contains('interno')),
    );
  });

  testWidgets('AsyncStateView muestra carga, datos y estado vacío', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AsyncStateView<String>(
            state: AsyncLoading<String>(),
            loadingMessage: 'Cargando datos...',
            dataBuilder: _buildData,
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Cargando datos...'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AsyncStateView<String>(
            state: AsyncData<String>('Ana'),
            dataBuilder: _buildData,
          ),
        ),
      ),
    );
    expect(find.text('Ana'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AsyncStateView<String>(
            state: AsyncEmpty<String>(message: 'Sin clientas'),
            dataBuilder: _buildData,
          ),
        ),
      ),
    );
    expect(find.text('Sin clientas'), findsOneWidget);
  });

  testWidgets('AsyncStateView muestra error seguro y permite reintentar', (
    WidgetTester tester,
  ) async {
    int retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncStateView<String>(
            state: AsyncError<String>(
              const ApiConflictException(),
              message: 'Horario ocupado',
            ),
            errorTitle: 'No se pudo guardar',
            onRetry: () => retries++,
            dataBuilder: _buildData,
          ),
        ),
      ),
    );

    expect(find.text('No se pudo guardar'), findsOneWidget);
    expect(find.text('Horario ocupado'), findsOneWidget);
    expect(find.textContaining('Null'), findsNothing);

    await tester.tap(find.text('Reintentar'));
    expect(retries, 1);
  });
}

/// Construye el contenido de ejemplo cuando hay datos disponibles.
Widget _buildData(BuildContext context, String data) {
  return Text(data);
}
