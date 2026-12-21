import 'package:flutter/material.dart';

/// Variante visual del logo de Pedimany.
enum BrandLogoVariant {
  /// Logo principal sobre fondos claros o cálidos.
  standard,

  /// Logo con plato blanco para fondos navy u oscuros.
  dark,
}

/// Widget reutilizable que muestra el sello de Pedimany sin deformarlo.
class BrandLogo extends StatelessWidget {
  /// Tamaño compacto recomendado para barras y espacios reducidos.
  static const double compactSize = 32;

  /// Tamaño normal recomendado para encabezados y tarjetas.
  static const double normalSize = 40;

  /// Tamaño en píxeles lógicos, igual para ancho y alto.
  final double size;

  /// Variante del asset según el fondo donde se muestra.
  final BrandLogoVariant variant;

  /// Si es `true`, el logo se oculta a lectores de pantalla por decorativo.
  final bool decorative;

  /// Nombre accesible cuando el logo no es decorativo.
  final String semanticLabel;

  /// Crea el logo de marca con tamaño y variante configurables.
  const BrandLogo({
    super.key,
    this.size = normalSize,
    this.variant = BrandLogoVariant.standard,
    this.decorative = false,
    this.semanticLabel = 'Pedimany',
  }) : assert(size > 0);

  /// Ruta del asset correspondiente a la variante activa.
  String get _assetPath => variant == BrandLogoVariant.dark
      ? 'assets/brand/pedimany-logo-dark.png'
      : 'assets/brand/pedimany-logo.png';

  /// Dibuja la imagen con proporción preservada y sin recolorear el asset.
  @override
  Widget build(BuildContext context) {
    final Widget image = Image.asset(
      _assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (decorative) {
      return ExcludeSemantics(child: image);
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(child: image),
    );
  }
}
