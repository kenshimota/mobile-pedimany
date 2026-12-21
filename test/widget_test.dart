import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/main.dart';
import 'package:mobile_pedimany/theme/app_theme.dart';
import 'package:mobile_pedimany/widgets/brand_logo.dart';

/// Verifica la pantalla inicial, el branding visible y el tema aplicado.
void main() {
  testWidgets('muestra el logo, el wordmark y el copy de administración', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(const PedimanyApp());

    expect(find.byType(BrandLogo), findsWidgets);
    expect(find.text('Pedimany'), findsWidgets);
    expect(find.text('Administración de tiendas de manicura'), findsOneWidget);
    expect(find.text('Agenda por tienda'), findsOneWidget);
    expect(find.text('Servicios y cobros'), findsOneWidget);
    expect(find.textContaining('Gestión de citas de manicura'), findsNothing);
    expect(find.bySemanticsLabel('Pedimany'), findsWidgets);
    handle.dispose();
  });

  testWidgets('aplica AppTheme.light sin colores de marca rosas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PedimanyApp());

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.theme, same(AppTheme.light));
    expect(app.theme?.colorScheme.primary, isNot(Colors.pink));
    expect(app.theme?.colorScheme.secondary, isNot(Colors.pink));
    expect(app.theme?.colorScheme.tertiary, isNot(Colors.pink));
  });
}
