import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_pedimany/theme/app_theme.dart';
import 'package:mobile_pedimany/theme/brand_colors.dart';

/// Comprueba los tokens de marca y la configuración del tema Material 3.
void main() {
  test('expone los tokens de color aprobados de Pedimany', () {
    expect(BrandColors.navy, const Color(0xFF2A2866));
    expect(BrandColors.navyStrong, const Color(0xFF1F1D4D));
    expect(BrandColors.blue, const Color(0xFF2772AF));
    expect(BrandColors.ice, const Color(0xFFDAE5EF));
    expect(BrandColors.veil, const Color(0xFFBCCDDC));
    expect(BrandColors.ink, const Color(0xFF1E2634));
    expect(BrandColors.warm, const Color(0xFFF7D1BB));
    expect(BrandColors.warmSoft, const Color(0xFFFDF4EF));
    expect(BrandColors.plate, const Color(0xFFFFFFFF));
    expect(BrandColors.bg, const Color(0xFFF8FBFD));
    expect(BrandColors.surface, const Color(0xFFFFFFFF));
    expect(BrandColors.success, const Color(0xFF2D9564));
    expect(BrandColors.warning, const Color(0xFFB47122));
    expect(BrandColors.error, const Color(0xFF9E1B3C));
    expect(BrandColors.textSecondary, const Color(0xFF4E5669));
  });

  test('construye el ColorScheme con la paleta navy, azul y semánticos', () {
    final ColorScheme scheme = AppTheme.light.colorScheme;

    expect(scheme.brightness, Brightness.light);
    expect(scheme.primary, BrandColors.navy);
    expect(scheme.onPrimary, BrandColors.plate);
    expect(scheme.primaryContainer, BrandColors.ice);
    expect(scheme.onPrimaryContainer, BrandColors.navyStrong);
    expect(scheme.secondary, BrandColors.blue);
    expect(scheme.onSecondary, BrandColors.plate);
    expect(scheme.tertiary, BrandColors.warm);
    expect(scheme.onTertiary, BrandColors.ink);
    expect(scheme.error, BrandColors.error);
    expect(scheme.onError, BrandColors.plate);
    expect(scheme.surface, BrandColors.surface);
    expect(scheme.onSurface, BrandColors.ink);
    expect(scheme.onSurfaceVariant, BrandColors.textSecondary);
    expect(scheme.outline, BrandColors.textSecondary);
    expect(scheme.outlineVariant, BrandColors.ice);
    expect(scheme.primary, isNot(Colors.pink));
  });

  test('aplica fondos, superficies y foco visible de marca', () {
    final ThemeData theme = AppTheme.light;

    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, BrandColors.bg);
    expect(AppTheme.focusRingWidth, 3);
    expect(AppTheme.focusRingOffset, 4);
    expect(AppTheme.focusRingColor, BrandColors.navy);
    expect(AppTheme.focusRingOnNavyColor, BrandColors.warm);
    expect(theme.appBarTheme.backgroundColor, BrandColors.surface);
    expect(theme.appBarTheme.foregroundColor, BrandColors.navy);
    expect(theme.appBarTheme.iconTheme?.color, BrandColors.blue);
    expect(theme.cardTheme.color, BrandColors.surface);
    expect(theme.cardTheme.elevation, 0);

    final RoundedRectangleBorder cardShape =
        theme.cardTheme.shape! as RoundedRectangleBorder;
    expect(cardShape.side.color, BrandColors.ice);
  });

  test('configura botones, inputs y texto secundario con los tokens', () {
    final ThemeData theme = AppTheme.light;
    final ButtonStyle filled = theme.filledButtonTheme.style!;

    expect(filled.backgroundColor?.resolve(<WidgetState>{}), BrandColors.navy);
    expect(
      filled.backgroundColor?.resolve(<WidgetState>{WidgetState.hovered}),
      BrandColors.navyStrong,
    );
    expect(
      filled.backgroundColor?.resolve(<WidgetState>{WidgetState.pressed}),
      BrandColors.navyStrong,
    );
    expect(filled.foregroundColor?.resolve(<WidgetState>{}), BrandColors.plate);

    final OutlineInputBorder focused =
        theme.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
    expect(focused.borderSide.color, BrandColors.navy);
    expect(focused.borderSide.width, AppTheme.focusRingWidth);

    expect(theme.inputDecorationTheme.fillColor, BrandColors.surface);
    expect(
      theme.inputDecorationTheme.enabledBorder,
      isA<OutlineInputBorder>().having(
        (OutlineInputBorder border) => border.borderSide.color,
        'borderSide.color',
        BrandColors.textSecondary,
      ),
    );
    expect(theme.textTheme.bodyMedium?.color, BrandColors.ink);
    expect(theme.textTheme.bodySmall?.color, BrandColors.textSecondary);
    expect(theme.textTheme.titleLarge?.color, BrandColors.navy);
  });
}
