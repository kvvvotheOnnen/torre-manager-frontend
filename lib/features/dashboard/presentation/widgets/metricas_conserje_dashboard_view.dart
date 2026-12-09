import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/charts/donut_chart.dart';
import '../../../../core/widgets/charts/horizontal_bar_chart.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../bloc/metricas_dashboard_bloc.dart';
import 'metricas_cards.dart';

class MetricasConserjeDashboardView extends StatelessWidget {
  const MetricasConserjeDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MetricasDashboardBloc>().state;
    final metricas = state.metricas;

    if (state.cargando && metricas == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.tieneError && metricas == null) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos cargar las métricas',
        message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    if (metricas == null || !metricas.tieneDatos) {
      return AppEmptyState(
        icon: Icons.insights_outlined,
        title: 'Sin métricas disponibles',
        message:
            'Cuando existan datos operativos del proyecto aparecerán aquí.',
        actionLabel: 'Actualizar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Resumen operativo',
          subtitle: 'Gráficos de operación diaria',
          trailing: IconButton(
            tooltip: 'Actualizar métricas',
            onPressed: state.cargando
                ? null
                : () => context.read<MetricasDashboardBloc>().add(
                    const MetricasDashboardRefrescadas(),
                  ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
        if (state.cargando) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;

            if (ancho < 1050) {
              return _LayoutApilado(metricas: metricas);
            }

            return _LayoutBento(metricas: metricas);
          },
        ),
      ],
    );
  }
}

class _LayoutBento extends StatelessWidget {
  const _LayoutBento({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final pendientes = _barrasPendientes(context, metricas);
    final laterales = <Widget>[
      if (metricas.unidades != null)
        MetricasUnidadesCard(metricas: metricas.unidades!),
      if (metricas.controlAcceso != null)
        _ControlAccesoCard(metricas: metricas.controlAcceso!),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pendientes.isNotEmpty && laterales.isNotEmpty)
          SizedBox(
            height: 400,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: MetricasBarrasCard(
                    titulo: 'Pendientes de gestión',
                    subtitulo: 'Tareas que requieren atención',
                    barras: pendientes,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(flex: 2, child: _ColumnaLateral(tarjetas: laterales)),
              ],
            ),
          )
        else if (pendientes.isNotEmpty)
          SizedBox(
            height: 260,
            child: MetricasBarrasCard(
              titulo: 'Pendientes de gestión',
              subtitulo: 'Tareas que requieren atención',
              barras: pendientes,
            ),
          )
        else if (laterales.isNotEmpty)
          SizedBox(height: 400, child: _ColumnaLateral(tarjetas: laterales)),
        if (_tieneMarketplace(metricas)) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(height: 230, child: _MarketplaceCard(metricas: metricas)),
        ],
      ],
    );
  }
}

class _LayoutApilado extends StatelessWidget {
  const _LayoutApilado({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final pendientes = _barrasPendientes(context, metricas);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pendientes.isNotEmpty) ...[
          SizedBox(
            height: 250,
            child: MetricasBarrasCard(
              titulo: 'Pendientes de gestión',
              subtitulo: 'Tareas que requieren atención',
              barras: pendientes,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (metricas.unidades != null) ...[
          SizedBox(
            height: 230,
            child: MetricasUnidadesCard(metricas: metricas.unidades!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (metricas.controlAcceso != null) ...[
          SizedBox(
            height: 230,
            child: _ControlAccesoCard(metricas: metricas.controlAcceso!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_tieneMarketplace(metricas))
          SizedBox(height: 230, child: _MarketplaceCard(metricas: metricas)),
      ],
    );
  }
}

class _ColumnaLateral extends StatelessWidget {
  const _ColumnaLateral({required this.tarjetas});

  final List<Widget> tarjetas;

  @override
  Widget build(BuildContext context) {
    if (tarjetas.length == 1) {
      return SizedBox(height: 400, child: tarjetas.first);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: tarjetas[0]),
        const SizedBox(height: AppSpacing.md),
        Expanded(child: tarjetas[1]),
      ],
    );
  }
}

class _ControlAccesoCard extends StatelessWidget {
  const _ControlAccesoCard({required this.metricas});

  final MetricasControlAccesoDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return MetricasBarrasCard(
      titulo: 'Control de acceso',
      subtitulo: 'Operación de hoy',
      trailing: IconButton(
        tooltip: 'Ver control de acceso',
        onPressed: () => context.push(AppRoutes.controlAcceso),
        icon: const Icon(Icons.arrow_forward_rounded, size: 20),
      ),
      barras: [
        BarraHorizontal(
          etiqueta: 'Visitas esperadas hoy',
          valor: metricas.visitasEsperadasHoy.toDouble(),
          valorTexto: '${metricas.visitasEsperadasHoy}',
          color: p.primary,
        ),
        BarraHorizontal(
          etiqueta: 'Accesos abiertos',
          valor: metricas.accesosAbiertos.toDouble(),
          valorTexto: '${metricas.accesosAbiertos}',
          color: p.accent,
        ),
      ],
    );
  }
}

class _MarketplaceCard extends StatelessWidget {
  const _MarketplaceCard({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final pendientes = metricas.publicacionesPendientes ?? 0;
    final disponibles = metricas.publicacionesDisponibles ?? 0;
    final total = pendientes + disponibles;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Marketplace',
            subtitle: 'Publicaciones por aprobar vs disponibles',
            trailing: IconButton(
              tooltip: 'Ver marketplace',
              onPressed: () => context.push(AppRoutes.marketplace),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Row(
                  children: [
                    DonutChart(
                      size: 104,
                      grosor: 12,
                      segmentos: [
                        DonutSegmento(
                          etiqueta: 'Por aprobar',
                          valor: pendientes.toDouble(),
                          color: p.accent,
                        ),
                        DonutSegmento(
                          etiqueta: 'Disponibles',
                          valor: disponibles.toDouble(),
                          color: p.success,
                        ),
                      ],
                      centro: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'publicaciones',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: DonutLegend(
                        segmentos: [
                          DonutSegmento(
                            etiqueta: 'Por aprobar',
                            valor: pendientes.toDouble(),
                            color: p.accent,
                          ),
                          DonutSegmento(
                            etiqueta: 'Disponibles',
                            valor: disponibles.toDouble(),
                            color: p.success,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<BarraHorizontal> _barrasPendientes(
  BuildContext context,
  MetricasOperativasDashboard metricas,
) {
  final p = context.palette;

  return [
    if (metricas.paquetesPendientes != null)
      BarraHorizontal(
        etiqueta: 'Paquetes sin retirar',
        valor: metricas.paquetesPendientes!.toDouble(),
        valorTexto: '${metricas.paquetesPendientes}',
        color: p.primary,
        onTap: () => context.push(AppRoutes.paqueteriaGestion),
      ),
    if (metricas.reservasPendientes != null)
      BarraHorizontal(
        etiqueta: 'Reservas por aprobar',
        valor: metricas.reservasPendientes!.toDouble(),
        valorTexto: '${metricas.reservasPendientes}',
        color: p.accent,
        onTap: () => context.push(AppRoutes.reservas),
      ),
    if (metricas.solicitudesResidentesPendientes != null)
      BarraHorizontal(
        etiqueta: 'Solicitudes de vinculación',
        valor: metricas.solicitudesResidentesPendientes!.toDouble(),
        valorTexto: '${metricas.solicitudesResidentesPendientes}',
        color: p.primaryDeep,
        onTap: () => context.push(AppRoutes.solicitudesResidente),
      ),
  ];
}

bool _tieneMarketplace(MetricasOperativasDashboard metricas) {
  return metricas.publicacionesPendientes != null ||
      metricas.publicacionesDisponibles != null;
}
