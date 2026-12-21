import 'package:flutter/material.dart';

/// Tokens de color de la identidad visual de Pedimany.
///
/// La marca se basa en un sello navy, ilustración azul, blanco y tonos
/// cálidos de piel. El verde se reserva para estados de éxito y nunca se usa
/// como color de marca.
abstract final class BrandColors {
  /// Azul marino principal de la marca (`#2A2866`).
  static const Color navy = Color(0xFF2A2866);

  /// Variante oscura de navy para hover, pulsado y fondos profundos (`#1F1D4D`).
  static const Color navyStrong = Color(0xFF1F1D4D);

  /// Azul de ilustración, enlaces e iconos (`#2772AF`).
  static const Color blue = Color(0xFF2772AF);

  /// Azul hielo para contenedores suaves y bordes de tarjetas (`#DAE5EF`).
  static const Color ice = Color(0xFFDAE5EF);

  /// Azul velo para bordes decorativos, divisores y estados deshabilitados (`#BCCDDC`).
  static const Color veil = Color(0xFFBCCDDC);

  /// Tinta principal para texto y trazos de ilustración (`#1E2634`).
  static const Color ink = Color(0xFF1E2634);

  /// Tono cálido de piel de la ilustración (`#F7D1BB`).
  static const Color warm = Color(0xFFF7D1BB);

  /// Superficie cálida muy suave para fondos de acento (`#FDF4EF`).
  static const Color warmSoft = Color(0xFFFDF4EF);

  /// Blanco puro para textos sobre navy, platos y tarjetas (`#FFFFFF`).
  static const Color plate = Color(0xFFFFFFFF);

  /// Fondo general claro de la aplicación (`#F8FBFD`).
  static const Color bg = Color(0xFFF8FBFD);

  /// Superficie de tarjetas, AppBar e inputs; comparte el blanco de [plate].
  static const Color surface = plate;

  /// Color semántico de éxito; solo estados correctos (`#2D9564`).
  static const Color success = Color(0xFF2D9564);

  /// Color semántico de aviso o atención (`#B47122`).
  static const Color warning = Color(0xFFB47122);

  /// Color semántico de error (`#9E1B3C`).
  static const Color error = Color(0xFF9E1B3C);

  /// Texto secundario y hints sobre superficies claras (`#4E5669`).
  static const Color textSecondary = Color(0xFF4E5669);
}
