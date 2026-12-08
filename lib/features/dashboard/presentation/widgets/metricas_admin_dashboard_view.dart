import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/charts/donut_chart.dart';
import '../../../../core/widgets/charts/horizontal_bar_chart.dart';
import '../../../../core/widgets/charts/line_chart.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../bloc/metricas_dashboard_bloc.dart';

class MetricasAdminDashboardView extends StatelessWidget {
  const MetricasAdminDashboardView({super.key});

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
          subtitle: 'Gráficos de interés de la comunidad',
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
            final dosColumnas = ancho >= 1050;

            if (!dosColumnas) {
              return _LayoutApilado(metricas: metricas);
            }

            return _LayoutBento(metricas: metricas);
          },
        ),
      ],
    );
  }
}

bool _tienePendientes(MetricasOperativasDashboard metricas) {
  return metricas.reservasPendientes != null ||
      metricas.paquetesPendientes != null ||
      metricas.publicacionesPendientes != null;
}

class _LayoutApilado extends StatelessWidget {
  const _LayoutApilado({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (metricas.gastosComunes != null) ...[
          SizedBox(
            height: 400,
            child: _TarjetaGastosComunes(metricas: metricas.gastosComunes!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (metricas.unidades != null) ...[
          SizedBox(
            height: 190,
            child: _TarjetaUnidades(metricas: metricas.unidades!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (metricas.votaciones != null) ...[
          SizedBox(
            height: 190,
            child: _TarjetaVotaciones(metricas: metricas.votaciones!),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_tienePendientes(metricas)) ...[
          SizedBox(height: 250, child: _TarjetaPendientes(metricas: metricas)),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _LayoutBento extends StatelessWidget {
  const _LayoutBento({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final laterales = <Widget>[
      if (metricas.unidades != null)
        _TarjetaUnidades(metricas: metricas.unidades!),
      if (metricas.votaciones != null)
        _TarjetaVotaciones(metricas: metricas.votaciones!),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (metricas.gastosComunes != null)
          SizedBox(
            height: 400,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: _TarjetaGastosComunes(
                    metricas: metricas.gastosComunes!,
                  ),
                ),
                if (laterales.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: _ColumnaLateral(tarjetas: laterales),
                  ),
                ],
              ],
            ),
          )
        else if (laterales.isNotEmpty)
          _ColumnaLateral(tarjetas: laterales),
        if (_tienePendientes(metricas)) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(height: 250, child: _TarjetaPendientes(metricas: metricas)),
        ],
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

class _TarjetaGastosComunes extends StatelessWidget {
  const _TarjetaGastosComunes({required this.metricas});

  final MetricasGastosComunesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final porcentaje = metricas.porcentajePagado.clamp(0, 100).toDouble();
    final balance = metricas.montoRecaudado - metricas.montoGastosOrdinarios;
    final balancePositivo = balance >= 0;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Gastos comunes',
            subtitle: metricas.periodoNombre ?? 'Sin períodos generados',
            trailing: IconButton(
              tooltip: 'Ver gastos comunes',
              onPressed: () => context.push(AppRoutes.gastosComunes),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              DonutChart(
                size: 104,
                grosor: 12,
                segmentos: [
                  DonutSegmento(
                    etiqueta: 'Pagadas',
                    valor: metricas.unidadesPagadas.toDouble(),
                    color: p.success,
                  ),
                  DonutSegmento(
                    etiqueta: 'Pendientes',
                    valor: (metricas.totalUnidades - metricas.unidadesPagadas)
                        .clamp(0, metricas.totalUnidades)
                        .toDouble(),
                    color: p.border,
                  ),
                ],
                centro: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${porcentaje.toStringAsFixed(1).replaceAll('.', ',')}%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${metricas.unidadesPagadas}/${metricas.totalUnidades}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  children: [
                    _MiniDato(
                      label: 'Recaudado',
                      value: formatearPrecio(metricas.montoRecaudado),
                      color: p.success,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _MiniDato(
                      label: 'Gastos ordinarios',
                      value: formatearPrecio(metricas.montoGastosOrdinarios),
                      color: p.primaryDeep,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _MiniDato(
                      label: balancePositivo ? 'Superávit' : 'Déficit',
                      value: formatearPrecio(balance.abs()),
                      color: balancePositivo ? p.success : p.danger,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LineChart(
            altura: 104,
            claveSeleccionada: metricas.periodo,
            mensajeVacio: 'Sin datos de recaudación.',
            puntos: [
              for (final punto in metricas.recaudacion)
                LineChartPoint(
                  etiqueta: _mesCorto(punto.nombre),
                  valor: punto.montoRecaudado.toDouble(),
                  clave: punto.periodo,
                  valorTexto: _montoCompacto(punto.montoRecaudado),
                  tooltip:
                      '${_capitalizar(punto.nombre)}: ${formatearPrecio(punto.montoRecaudado)}',
                ),
            ],
          ),
          const Spacer(),
          HorizontalBarChart(
            altoBarra: 7,
            barras: [
              BarraHorizontal(
                etiqueta: 'Recaudado',
                valor: metricas.montoRecaudado.toDouble(),
                valorTexto: formatearPrecio(metricas.montoRecaudado),
                color: p.success,
              ),
              BarraHorizontal(
                etiqueta: 'Gastos ordinarios',
                valor: metricas.montoGastosOrdinarios.toDouble(),
                valorTexto: formatearPrecio(metricas.montoGastosOrdinarios),
                color: p.primaryDeep,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaUnidades extends StatelessWidget {
  const _TarjetaUnidades({required this.metricas});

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
          Expanded(
            child: Row(
              children: [
                DonutChart(
                  size: 96,
                  grosor: 11,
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
          ),
        ],
      ),
    );
  }
}

class _TarjetaVotaciones extends StatelessWidget {
  const _TarjetaVotaciones({required this.metricas});

  final MetricasVotacionesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final total = metricas.activas + metricas.programadas + metricas.cerradas;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Votaciones',
            subtitle: 'Distribución por estado',
            trailing: IconButton(
              tooltip: 'Ver votaciones',
              onPressed: () => context.push(AppRoutes.votaciones),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Row(
              children: [
                DonutChart(
                  size: 96,
                  grosor: 11,
                  segmentos: [
                    DonutSegmento(
                      etiqueta: 'Activas',
                      valor: metricas.activas.toDouble(),
                      color: p.success,
                    ),
                    DonutSegmento(
                      etiqueta: 'Programadas',
                      valor: metricas.programadas.toDouble(),
                      color: p.primary,
                    ),
                    DonutSegmento(
                      etiqueta: 'Cerradas',
                      valor: metricas.cerradas.toDouble(),
                      color: p.inkMuted,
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
                        'votaciones',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DonutLegend(
                        segmentos: [
                          DonutSegmento(
                            etiqueta: 'Activas',
                            valor: metricas.activas.toDouble(),
                            color: p.success,
                          ),
                          DonutSegmento(
                            etiqueta: 'Programadas',
                            valor: metricas.programadas.toDouble(),
                            color: p.primary,
                          ),
                          DonutSegmento(
                            etiqueta: 'Cerradas',
                            valor: metricas.cerradas.toDouble(),
                            color: p.inkMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${metricas.totalVotos} votos emitidos',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaPendientes extends StatelessWidget {
  const _TarjetaPendientes({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Pendientes de operación',
            subtitle: 'Tareas que requieren atención',
          ),
          const SizedBox(height: AppSpacing.md),
          HorizontalBarChart(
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
          ),
        ],
      ),
    );
  }
}

class _MiniDato extends StatelessWidget {
  const _MiniDato({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: p.inkMuted),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

String _capitalizar(String texto) {
  if (texto.isEmpty) return texto;
  return texto[0].toUpperCase() + texto.substring(1);
}

String _mesCorto(String nombre) {
  final mes = nombre.split(' ').first;
  if (mes.length <= 3) return _capitalizar(mes);
  return _capitalizar(mes.substring(0, 3));
}

String _montoCompacto(int valor) {
  if (valor >= 1000000) {
    return '\$${(valor / 1000000).toStringAsFixed(1)}M';
  }
  if (valor >= 1000) {
    return '\$${(valor / 1000).toStringAsFixed(0)}k';
  }
  return '\$$valor';
}
