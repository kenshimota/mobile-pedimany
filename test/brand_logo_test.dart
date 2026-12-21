import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/widgets/brand_logo.dart';

/// Verifica el widget de logo: proporciones, asset, variante y accesibilidad.
void main() {
  testWidgets('muestra el logo normal a 40 px sin deformar ni recolorear', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: BrandLogo())),
      ),
    );

    final Image image = tester.widget<Image>(find.byType(Image));
    expect(image.width, BrandLogo.normalSize);
    expect(image.height, BrandLogo.normalSize);
    expect(image.fit, BoxFit.contain);
    expect(image.color, isNull);
    expect(find.byType(ColorFiltered), findsNothing);
    expect(
      (image.image as AssetImage).assetName,
      'assets/brand/pedimany-logo.png',
    );
    expect(find.bySemanticsLabel('Pedimany'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('usa el asset oscuro y tamaño compacto con Semantics', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: BrandLogo(
              size: BrandLogo.compactSize,
              variant: BrandLogoVariant.dark,
              semanticLabel: 'Logotipo de Pedimany',
            ),
          ),
        ),
      ),
    );

    final Image image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 32);
    expect(image.height, 32);
    expect(image.fit, BoxFit.contain);
    expect(
      (image.image as AssetImage).assetName,
      'assets/brand/pedimany-logo-dark.png',
    );
    expect(find.bySemanticsLabel('Logotipo de Pedimany'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('oculta el logo a lectores de pantalla cuando es decorativo', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: BrandLogo(decorative: true))),
      ),
    );

    expect(find.bySemanticsLabel('Pedimany'), findsNothing);
    expect(find.byType(ExcludeSemantics), findsWidgets);
    handle.dispose();
  });
}
