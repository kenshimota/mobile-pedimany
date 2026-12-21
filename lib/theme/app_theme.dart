import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'brand_scheme.dart';

/// Tema Material 3 de Pedimany construido con los tokens de [BrandColors].
abstract final class AppTheme {
  /// Grosor del anillo de foco visible en píxeles lógicos.
  static const double focusRingWidth = 3;

  /// Separación del anillo de foco respecto al borde del control.
  static const double focusRingOffset = 4;

  /// Color del anillo de foco sobre superficies claras.
  static const Color focusRingColor = BrandColors.navy;

  /// Color del anillo de foco sobre superficies navy.
  static const Color focusRingOnNavyColor = BrandColors.warm;

  /// Tema claro de marca que utiliza la aplicación.
  static final ThemeData light = _buildLightTheme();

  /// Tamaño mínimo táctil compartido por los botones de la app.
  static const WidgetStatePropertyAll<Size> _buttonMinimumSize =
      WidgetStatePropertyAll<Size>(Size(48, 48));

  /// Tipografía compartida por botones rellenos y contorneados.
  static const WidgetStatePropertyAll<TextStyle> _buttonTextStyle =
      WidgetStatePropertyAll<TextStyle>(
        TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.2),
      );

  /// Radio estándar de botones, tarjetas e inputs.
  static const double _controlRadius = 12;

  /// Construye el relleno horizontal y vertical de un botón.
  static WidgetStatePropertyAll<EdgeInsetsGeometry> _buttonPadding({
    required double horizontal,
    required double vertical,
  }) {
    return WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
    );
  }

  /// Construye el borde redondeado compartido por los botones.
  static WidgetStatePropertyAll<OutlinedBorder> _buttonShape(double radius) {
    return WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
      ),
    );
  }

  /// Construye un borde de input redondeado con color y grosor dados.
  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(_controlRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Construye el [ThemeData] completo con esquema, tipografía y componentes.
  static ThemeData _buildLightTheme() {
    final ColorScheme scheme = BrandScheme.light;
    final ThemeData base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: BrandColors.bg,
      canvasColor: BrandColors.bg,
      dividerColor: BrandColors.ice,
      disabledColor: BrandColors.veil,
      focusColor: BrandColors.navy.withValues(alpha: 0.14),
      hoverColor: BrandColors.ice.withValues(alpha: 0.55),
      highlightColor: BrandColors.ice.withValues(alpha: 0.35),
      splashColor: BrandColors.ice.withValues(alpha: 0.45),
      textTheme: BrandScheme.textTheme(base.textTheme),
      appBarTheme: _buildAppBarTheme(),
      filledButtonTheme: FilledButtonThemeData(
        style: _buildFilledButtonStyle(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buildFilledButtonStyle(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buildOutlinedButtonStyle(),
      ),
      textButtonTheme: TextButtonThemeData(style: _buildTextButtonStyle()),
      inputDecorationTheme: _buildInputDecorationTheme(),
      cardTheme: _buildCardTheme(),
      iconTheme: const IconThemeData(color: BrandColors.blue, size: 24),
      dividerTheme: const DividerThemeData(
        color: BrandColors.ice,
        thickness: 1,
        space: 1,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: BrandColors.blue,
        selectionColor: BrandColors.ice,
        selectionHandleColor: BrandColors.blue,
      ),
    );
  }

  /// Estilo del AppBar: superficie blanca con título navy e iconos azules.
  static AppBarThemeData _buildAppBarTheme() {
    return const AppBarThemeData(
      backgroundColor: BrandColors.surface,
      foregroundColor: BrandColors.navy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: BrandColors.blue, size: 24),
      actionsIconTheme: IconThemeData(color: BrandColors.blue, size: 24),
      titleTextStyle: TextStyle(
        color: BrandColors.navy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    );
  }

  /// Estilo compartido por botones primarios rellenos (navy → navyStrong).
  static ButtonStyle _buildFilledButtonStyle() {
    return ButtonStyle(
      elevation: const WidgetStatePropertyAll<double>(0),
      minimumSize: _buttonMinimumSize,
      padding: _buttonPadding(horizontal: 20, vertical: 14),
      shape: _buttonShape(_controlRadius),
      textStyle: _buttonTextStyle,
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return BrandColors.veil;
        }
        final bool active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused);
        return active ? BrandColors.navyStrong : BrandColors.navy;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return BrandColors.textSecondary;
        }
        return BrandColors.plate;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.focused)) {
          return BrandColors.warm.withValues(alpha: 0.22);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return BrandColors.plate.withValues(alpha: 0.08);
        }
        return null;
      }),
    );
  }

  /// Estilo de botones secundarios con borde visible y texto navy.
  static ButtonStyle _buildOutlinedButtonStyle() {
    return ButtonStyle(
      minimumSize: _buttonMinimumSize,
      padding: _buttonPadding(horizontal: 20, vertical: 14),
      shape: _buttonShape(_controlRadius),
      textStyle: _buttonTextStyle,
      backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return BrandColors.bg;
        }
        if (states.contains(WidgetState.pressed)) {
          return BrandColors.ice;
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused)) {
          return BrandColors.warmSoft;
        }
        return BrandColors.surface;
      }),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return BrandColors.textSecondary;
        }
        return BrandColors.navy;
      }),
      side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(
            color: AppTheme.focusRingColor,
            width: focusRingWidth,
          );
        }
        if (states.contains(WidgetState.disabled)) {
          return const BorderSide(color: BrandColors.ice, width: 1.5);
        }
        return const BorderSide(color: BrandColors.textSecondary, width: 1.5);
      }),
    );
  }

  /// Estilo de botones de texto y enlaces en azul de marca.
  static ButtonStyle _buildTextButtonStyle() {
    return ButtonStyle(
      minimumSize: _buttonMinimumSize,
      padding: _buttonPadding(horizontal: 14, vertical: 12),
      shape: _buttonShape(10),
      foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.disabled)) {
          return BrandColors.veil;
        }
        if (states.contains(WidgetState.pressed)) {
          return BrandColors.navyStrong;
        }
        return BrandColors.blue;
      }),
      overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.focused)) {
          return BrandColors.navy.withValues(alpha: 0.10);
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return BrandColors.ice;
        }
        return null;
      }),
    );
  }

  /// Estilo de campos de formulario con borde neutral y foco navy de 3 px.
  static InputDecorationThemeData _buildInputDecorationTheme() {
    final OutlineInputBorder enabledBorder = _inputBorder(
      BrandColors.textSecondary,
      width: 1.2,
    );
    final OutlineInputBorder focusedBorder = _inputBorder(
      AppTheme.focusRingColor,
      width: focusRingWidth,
    );
    final OutlineInputBorder disabledBorder = _inputBorder(BrandColors.ice);
    final OutlineInputBorder errorBorder = _inputBorder(
      BrandColors.error,
      width: 1.2,
    );
    final OutlineInputBorder focusedErrorBorder = _inputBorder(
      BrandColors.error,
      width: focusRingWidth,
    );
    return InputDecorationThemeData(
      filled: true,
      fillColor: BrandColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: BrandColors.textSecondary),
      labelStyle: const TextStyle(color: BrandColors.textSecondary),
      floatingLabelStyle: const TextStyle(
        color: BrandColors.navy,
        fontWeight: FontWeight.w600,
      ),
      prefixIconColor: BrandColors.blue,
      suffixIconColor: BrandColors.textSecondary,
      iconColor: BrandColors.blue,
      errorStyle: const TextStyle(color: BrandColors.error),
      border: enabledBorder,
      enabledBorder: enabledBorder,
      disabledBorder: disabledBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
    );
  }

  /// Estilo de tarjetas blancas con borde ice y sin sombra.
  static CardThemeData _buildCardTheme() {
    return const CardThemeData(
      color: BrandColors.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: BrandColors.ice),
      ),
    );
  }
}
