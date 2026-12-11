import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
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

/// Lo recaudado por pagos de reservas de instalaciones extra en el mes en
/// curso. Se muestra aparte del gasto común para no alterar su balance.
class MetricasRecaudacionReservasCard extends StatelessWidget {
  const MetricasRecaudacionReservasCard({super.key, required this.metricas});

  final MetricasRecaudacionReservasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final pagos = metricas.pagos;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Instalaciones extra',
            subtitle: 'Recaudado en ${metricas.periodoNombre}',
            trailing: IconButton(
              tooltip: 'Ver reservas',
              onPressed: () => context.push(AppRoutes.reservas),
              icon: const Icon(Icons.event_available_outlined, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: p.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Icon(Icons.payments_outlined, color: p.success),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatearPrecio(metricas.montoRecaudado),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      pagos == 1 ? '1 pago aprobado' : '$pagos pagos aprobados',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                      ),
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

    return MetricasContadoresCard(
      titulo: 'Pendientes de operación',
      subtitulo: 'Tareas que requieren atención',
      contadores: [
        if (metricas.reservasPendientes != null)
          ContadorMetrica(
            label: 'Reservas por aprobar',
            valor: metricas.reservasPendientes!,
            icono: Icons.event_note_outlined,
            color: p.accent,
            onTap: () => context.push(AppRoutes.reservas),
          ),
        if (metricas.paquetesPendientes != null)
          ContadorMetrica(
            label: 'Paquetes sin retirar',
            valor: metricas.paquetesPendientes!,
            icono: Icons.inventory_2_outlined,
            color: p.primary,
            onTap: () => context.push(AppRoutes.paqueteriaGestion),
          ),
        if (metricas.publicacionesPendientes != null)
          ContadorMetrica(
            label: 'Marketplace por aprobar',
            valor: metricas.publicacionesPendientes!,
            icono: Icons.storefront_outlined,
            color: p.primaryDeep,
            onTap: () => context.push(AppRoutes.marketplace),
          ),
        if (metricas.solicitudesResidentesPendientes != null)
          ContadorMetrica(
            label: 'Solicitudes de residentes',
            valor: metricas.solicitudesResidentesPendientes!,
            icono: Icons.person_add_alt_1_outlined,
            color: p.success,
            onTap: () => context.push(AppRoutes.solicitudesResidente),
          ),
      ],
    );
  }
}

class ContadorMetrica {
  const ContadorMetrica({
    required this.label,
    required this.valor,
    required this.icono,
    required this.color,
    this.onTap,
  });

  final String label;
  final int valor;
  final IconData icono;
  final Color color;
  final VoidCallback? onTap;
}

class MetricasContadoresCard extends StatelessWidget {
  const MetricasContadoresCard({
    super.key,
    required this.titulo,
    required this.contadores,
    this.subtitulo,
    this.trailing,
  });

  final String titulo;
  final String? subtitulo;
  final Widget? trailing;
  final List<ContadorMetrica> contadores;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: titulo, subtitle: subtitulo, trailing: trailing),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 460) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < contadores.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _ContadorVertical(contador: contadores[i]),
                        ),
                      ],
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < contadores.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      Expanded(
                        child: _ContadorHorizontal(contador: contadores[i]),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ContadorVertical extends StatelessWidget {
  const _ContadorVertical({required this.contador});

  final ContadorMetrica contador;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final contenido = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: contador.color.withValues(alpha: 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: contador.color.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: contador.color.withValues(alpha: 0.14),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(contador.icono, color: contador.color, size: 24),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${contador.valor}',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            contador.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
        ],
      ),
    );

    if (contador.onTap == null) return contenido;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: contador.onTap,
        child: contenido,
      ),
    );
  }
}

class _ContadorHorizontal extends StatelessWidget {
  const _ContadorHorizontal({required this.contador});

  final ContadorMetrica contador;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final contenido = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: contador.color.withValues(alpha: 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: contador.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: contador.color.withValues(alpha: 0.14),
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(contador.icono, color: contador.color, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              contador.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${contador.valor}',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (contador.onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: p.inkMuted),
          ],
        ],
      ),
    );

    if (contador.onTap == null) return contenido;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: contador.onTap,
        child: contenido,
      ),
    );
  }
}
