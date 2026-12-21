import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_pedimany/main.dart';

void main() {
  testWidgets('muestra la pantalla inicial de Pedimany', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PedimanyApp());

    expect(find.text('Pedimany'), findsOneWidget);
    expect(find.text('Gestión de citas de manicura'), findsOneWidget);
  });
}
