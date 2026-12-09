import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/charts/donut_chart.dart';
import '../../../../core/widgets/charts/horizontal_bar_chart.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';

class MetricasUnidadesCard extends StatelessWidget {
  const MetricasUnidadesCard({super.key, required this.metricas});

  final MetricasUnidadesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final total = metricas.total;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Unidades y residentes',
            subtitle: 'Vínculos activos',
            trailing: IconButton(
              tooltip: 'Gestionar residentes',
              onPressed: () => context.push(AppRoutes.solicitudesResidente),
              icon: const Icon(Icons.people_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              DonutChart(
                size: 84,
                grosor: 10,
                segmentos: [
                  DonutSegmento(
                    etiqueta: 'Con residentes',
                    valor: metricas.conResidentes.toDouble(),
                    color: p.success,
                  ),
                  DonutSegmento(
                    etiqueta: 'Sin residentes',
                    valor: metricas.sinResidentes.toDouble(),
                    color: p.danger,
                  ),
                ],
                centro: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'unidades',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: DonutLegend(
                  segmentos: [
                    DonutSegmento(
                      etiqueta: 'Con residentes',
                      valor: metricas.conResidentes.toDouble(),
                      color: p.success,
                    ),
                    DonutSegmento(
                      etiqueta: 'Sin residentes',
                      valor: metricas.sinResidentes.toDouble(),
                      color: p.danger,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MetricasBarrasCard extends StatelessWidget {
  const MetricasBarrasCard({
    super.key,
    required this.titulo,
    required this.barras,
    this.subtitulo,
    this.trailing,
  });

  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final List<BarraHorizontal> barras;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: titulo, subtitle: subtitulo, trailing: trailing),
          const SizedBox(height: AppSpacing.md),
          HorizontalBarChart(barras: barras),
        ],
      ),
    );
  }
}

class MetricasPendientesCard extends StatelessWidget {
  const MetricasPendientesCard({super.key, required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return MetricasBarrasCard(
      titulo: 'Pendientes de operación',
      subtitulo: 'Tareas que requieren atención',
      barras: [
        if (metricas.reservasPendientes != null)
          BarraHorizontal(
            etiqueta: 'Reservas por aprobar',
            valor: metricas.reservasPendientes!.toDouble(),
            valorTexto: '${metricas.reservasPendientes}',
            color: p.accent,
            onTap: () => context.push(AppRoutes.reservas),
          ),
        if (metricas.paquetesPendientes != null)
          BarraHorizontal(
            etiqueta: 'Paquetes sin retirar',
            valor: metricas.paquetesPendientes!.toDouble(),
            valorTexto: '${metricas.paquetesPendientes}',
            color: p.primary,
            onTap: () => context.push(AppRoutes.paqueteriaGestion),
          ),
        if (metricas.publicacionesPendientes != null)
          BarraHorizontal(
            etiqueta: 'Marketplace por aprobar',
            valor: metricas.publicacionesPendientes!.toDouble(),
            valorTexto: '${metricas.publicacionesPendientes}',
            color: p.primaryDeep,
            onTap: () => context.push(AppRoutes.marketplace),
          ),
      ],
    );
  }
}
