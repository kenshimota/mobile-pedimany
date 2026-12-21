import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';

/// Datos de una tarjeta informativa de módulo de administración.
class _FeatureData {
  /// Icono representativo del módulo.
  final IconData icon;

  /// Título breve del módulo.
  final String title;

  /// Descripción del valor que aporta el módulo.
  final String description;

  /// Crea los datos de una tarjeta informativa.
  const _FeatureData({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Rejilla adaptable con los módulos que administra Pedimany.
class FeatureGrid extends StatelessWidget {
  /// Crea la rejilla de módulos de administración.
  const FeatureGrid({super.key});

  /// Módulos de ejemplo del dominio de administración de tiendas.
  static const List<_FeatureData> _features = [
    _FeatureData(
      icon: Icons.calendar_month_rounded,
      title: 'Agenda por tienda',
      description: 'Planifica citas y servicios de cada tienda y manicurista.',
    ),
    _FeatureData(
      icon: Icons.people_alt_rounded,
      title: 'Clientas y manicuristas',
      description:
          'Cada manicurista pertenece a una tienda y una clienta puede serlo '
          'de varias.',
    ),
    _FeatureData(
      icon: Icons.storefront_rounded,
      title: 'Operación por sede',
      description:
          'Revisa la operación de cada tienda sin mezclar su información.',
    ),
    _FeatureData(
      icon: Icons.receipt_long_rounded,
      title: 'Servicios y cobros',
      description:
          'Da seguimiento a servicios emitidos y confirma su cobro completo.',
    ),
  ];

  /// Distribuye las tarjetas en una o dos columnas según el ancho.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 640;
        final double itemWidth = wide
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final _FeatureData feature in _features)
              SizedBox(
                width: itemWidth,
                child: _FeatureSummaryCard(data: feature),
              ),
          ],
        );
      },
    );
  }
}

/// Tarjeta informativa con icono azul, título navy y descripción.
class _FeatureSummaryCard extends StatelessWidget {
  /// Datos que muestra la tarjeta.
  final _FeatureData data;

  /// Crea una tarjeta informativa a partir de sus datos.
  const _FeatureSummaryCard({required this.data});

  /// Dibuja el icono, el título y la descripción del módulo.
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: BrandColors.warmSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BrandColors.ice),
              ),
              child: Icon(data.icon, color: BrandColors.blue, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: textTheme.titleMedium?.copyWith(
                      color: BrandColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: BrandColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
