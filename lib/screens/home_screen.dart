import 'package:flutter/material.dart';

import '../core/api/health_service.dart';
import '../theme/brand_colors.dart';
import '../widgets/brand_logo.dart';
import '../widgets/feature_grid.dart';
import '../widgets/health_status_card.dart';

/// Pantalla inicial de Pedimany con la identidad visual de la marca.
class HomeScreen extends StatelessWidget {
  /// Verificador de salud del API que alimenta la tarjeta de estado.
  final HealthChecker? healthChecker;

  /// Crea la pantalla inicial de la aplicación.
  const HomeScreen({super.key, this.healthChecker});

  /// Construye la barra superior y el contenido inicial de administración.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: BrandLogo.compactSize, decorative: true),
            const SizedBox(width: 10),
            Text(
              'Pedimany',
              style: Theme.of(context).appBarTheme.titleTextStyle,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                const _HeroPanel(),
                const SizedBox(height: 20),
                HealthStatusCard(healthChecker: healthChecker),
                const SizedBox(height: 28),
                const _SectionHeading(),
                const SizedBox(height: 14),
                const FeatureGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Panel principal con el logo oscuro y el mensaje de marca.
class _HeroPanel extends StatelessWidget {
  /// Crea el panel principal de bienvenida.
  const _HeroPanel();

  /// Dibuja el sello, el wordmark y el copy de administración.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BrandColors.navy, BrandColors.navyStrong],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HeroHeader(),
          const SizedBox(height: 18),
          Text(
            'Organiza la agenda, las clientas y el cobro de servicios de cada '
            'tienda en un solo lugar, con una vista clara por sede y manicurista.',
            style: textTheme.bodyMedium?.copyWith(
              color: BrandColors.ice,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 56,
            height: 4,
            decoration: BoxDecoration(
              color: BrandColors.warm,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Encabezado del panel principal con el sello y el wordmark de Pedimany.
class _HeroHeader extends StatelessWidget {
  /// Crea el encabezado del panel principal.
  const _HeroHeader();

  /// Dibuja el logo oscuro, el wordmark y el subtítulo de marca.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const BrandLogo(
          size: 64,
          variant: BrandLogoVariant.dark,
          decorative: true,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pedimany',
                style: textTheme.headlineMedium?.copyWith(
                  color: BrandColors.plate,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Administración de tiendas de manicura',
                style: textTheme.titleMedium?.copyWith(color: BrandColors.ice),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Encabezado de la sección que resume los módulos de administración.
class _SectionHeading extends StatelessWidget {
  /// Crea el encabezado de sección.
  const _SectionHeading();

  /// Dibuja el título y el texto de apoyo de la sección.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lo que administras en Pedimany', style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Una base visual clara para gestionar citas, equipos y cobros por '
          'tienda.',
          style: textTheme.bodyMedium?.copyWith(
            color: BrandColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
