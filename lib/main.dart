import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Punto de entrada de la aplicación móvil de Pedimany.
void main() {
  runApp(const PedimanyApp());
}

/// Aplicación raíz para la administración de tiendas de manicura.
class PedimanyApp extends StatelessWidget {
  /// Crea la aplicación raíz de Pedimany.
  const PedimanyApp({super.key});

  /// Construye la aplicación con el tema de marca y la pantalla inicial.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pedimany',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
