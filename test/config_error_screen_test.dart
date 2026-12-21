import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/main.dart';

/// Verifica la pantalla de error cuando falta o es inválida la configuración.
void main() {
  testWidgets('muestra el mensaje claro de configuración del API', (
    WidgetTester tester,
  ) async {
    const String message =
        'API_BASE_URL no está configurada. Usa '
        '--dart-define=API_BASE_URL=https://tu-api.example.com';

    await tester.pumpWidget(const PedimanyConfigErrorApp(message: message));

    expect(find.text('Configuración del API'), findsOneWidget);
    expect(find.text(message), findsOneWidget);
  });
}
