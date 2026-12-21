import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// Esquema de color y jerarquía tipográfica base de Pedimany.
abstract final class BrandScheme {
  /// Esquema de color Material 3 alineado con la paleta de Pedimany.
  static ColorScheme get light => const ColorScheme.light(
    primary: BrandColors.navy,
    onPrimary: BrandColors.plate,
    primaryContainer: BrandColors.ice,
    onPrimaryContainer: BrandColors.navyStrong,
    secondary: BrandColors.blue,
    onSecondary: BrandColors.plate,
    secondaryContainer: BrandColors.ice,
    onSecondaryContainer: BrandColors.navyStrong,
    tertiary: BrandColors.warm,
    onTertiary: BrandColors.ink,
    tertiaryContainer: BrandColors.warmSoft,
    onTertiaryContainer: BrandColors.ink,
    error: BrandColors.error,
    onError: BrandColors.plate,
    errorContainer: BrandColors.error,
    onErrorContainer: BrandColors.plate,
    surface: BrandColors.surface,
    onSurface: BrandColors.ink,
    surfaceDim: BrandColors.bg,
    surfaceBright: BrandColors.surface,
    surfaceContainerLowest: BrandColors.surface,
    surfaceContainerLow: BrandColors.bg,
    surfaceContainer: BrandColors.bg,
    surfaceContainerHigh: BrandColors.surface,
    surfaceContainerHighest: BrandColors.ice,
    onSurfaceVariant: BrandColors.textSecondary,
    outline: BrandColors.textSecondary,
    outlineVariant: BrandColors.ice,
    shadow: BrandColors.ink,
    scrim: BrandColors.ink,
    inverseSurface: BrandColors.navyStrong,
    onInverseSurface: BrandColors.plate,
    inversePrimary: BrandColors.warm,
    surfaceTint: BrandColors.surface,
  );

  /// Aplica la jerarquía navy/ink y los textos secundarios a la tipografía.
  static TextTheme textTheme(TextTheme base) {
    final TextTheme colored = base.apply(
      bodyColor: BrandColors.ink,
      displayColor: BrandColors.navy,
    );
    return colored.copyWith(
      headlineMedium: colored.headlineMedium?.copyWith(
        color: BrandColors.navy,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      headlineSmall: colored.headlineSmall?.copyWith(
        color: BrandColors.navy,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      titleLarge: colored.titleLarge?.copyWith(
        color: BrandColors.navy,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: colored.titleMedium?.copyWith(
        color: BrandColors.navy,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: colored.bodyLarge?.copyWith(
        color: BrandColors.ink,
        height: 1.5,
      ),
      bodyMedium: colored.bodyMedium?.copyWith(
        color: BrandColors.ink,
        height: 1.45,
      ),
      bodySmall: colored.bodySmall?.copyWith(
        color: BrandColors.textSecondary,
        height: 1.4,
      ),
      labelLarge: colored.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: colored.labelMedium?.copyWith(
        color: BrandColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
