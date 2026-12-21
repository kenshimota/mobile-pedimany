import 'package:flutter/material.dart';

/// Punto de entrada de la aplicación móvil de Pedimany.
void main() {
  runApp(const PedimanyApp());
}

/// Aplicación raíz para la gestión de citas de manicura.
class PedimanyApp extends StatelessWidget {
  const PedimanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pedimany',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

/// Pantalla inicial de Pedimany.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pedimany')),
      body: const Center(child: Text('Gestión de citas de manicura')),
    );
  }
}
