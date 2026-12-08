import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/charts/donut_chart.dart';
import '../../../../core/widgets/charts/line_chart.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/metricas_gasto_comun.dart';
import '../bloc/metricas_gasto_comun_bloc.dart';

class MetricasGastoComunView extends StatefulWidget {
  const MetricasGastoComunView({super.key});

  @override
  State<MetricasGastoComunView> createState() => _MetricasGastoComunViewState();
}

class _MetricasGastoComunViewState extends State<MetricasGastoComunView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MetricasGastoComunBloc>().add(const MetricasSolicitadas());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MetricasGastoComunBloc, MetricasGastoComunState>(
      listenWhen: (previous, current) =>
          current.mensaje != null && current.mensaje != previous.mensaje,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
        context.read<MetricasGastoComunBloc>().add(
          const MensajeMetricasConsumido(),
        );
      },
      builder: (context, state) {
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
            message:
                state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<MetricasGastoComunBloc>().add(
              const MetricasSolicitadas(),
            ),
          );
        }

        if (metricas == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (metricas.periodos.isEmpty) {
          return _SinPeriodos(metricas: metricas);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SelectorPeriodo(metricas: metricas),
            const SizedBox(height: AppSpacing.lg),
            _ResumenMetricas(metricas: metricas),
            const SizedBox(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _CardDonut(metricas: metricas)),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(child: _CardRecaudacion(metricas: metricas)),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CardDonut(metricas: metricas),
                    const SizedBox(height: AppSpacing.lg),
                    _CardRecaudacion(metricas: metricas),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _CardRecaudadoVsGastos(metricas: metricas),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Las métricas se actualizarán cuando se registren pagos de residentes.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.inkMuted),
            ),
          ],
        );
      },
    );
  }
}

class _SelectorPeriodo extends StatelessWidget {
  const _SelectorPeriodo({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Icon(Icons.calendar_month_outlined, color: context.palette.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DropdownButtonFormField<String>(
              key: ValueKey(metricas.periodoSeleccionado),
              initialValue: metricas.periodoSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Período',
                helperText: 'Selecciona el mes a consultar',
              ),
              items: metricas.periodos
                  .map(
                    (periodo) => DropdownMenuItem(
                      value: periodo.periodo,
                      child: Text(_capitalizar(periodo.nombre)),
                    ),
                  )
                  .toList(),
              onChanged: (periodo) {
                if (periodo != null) {
                  context.read<MetricasGastoComunBloc>().add(
                    PeriodoMetricaCambiado(periodo),
                  );
                }
              },
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Actualizar métricas',
            onPressed: () => context.read<MetricasGastoComunBloc>().add(
              MetricasSolicitadas(periodo: metricas.periodoSeleccionado),
            ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    );
  }
}

class _ResumenMetricas extends StatelessWidget {
  const _ResumenMetricas({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        final ancho =
            (constraints.maxWidth - AppSpacing.md * (columnas - 1)) / columnas;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: ancho,
              child: _TarjetaResumen(
                icon: Icons.apartment_rounded,
                label: 'Unidades totales',
                value: '${metricas.totalUnidades}',
                color: context.palette.primary,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _TarjetaResumen(
                icon: Icons.check_circle_outline_rounded,
                label: 'Unidades pagadas',
                value: '${metricas.unidadesPagadas}',
                color: context.palette.success,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _TarjetaResumen(
                icon: Icons.percent_rounded,
                label: 'Porcentaje pagado',
                value:
                    '${metricas.porcentajePagado.toStringAsFixed(1).replaceAll('.', ',')}%',
                color: context.palette.accent,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _TarjetaResumen(
                icon: Icons.payments_outlined,
                label: 'Monto recaudado',
                value: formatearPrecio(metricas.montoRecaudado),
                color: context.palette.primaryDeep,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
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

class _CardRecaudadoVsGastos extends StatelessWidget {
  const _CardRecaudadoVsGastos({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final gastos = metricas.montoGastosOrdinarios;
    final sinGastos = gastos <= 0;
    final cobertura = metricas.porcentajeCoberturaGastos;
    final barra = (cobertura / 100).clamp(0.0, 1.0);
    final balance = metricas.balanceGastos;
    final positivo = balance >= 0;
    final colorBalance = positivo ? p.success : p.danger;
    final etiquetaBalance = sinGastos
        ? 'SIN GASTOS'
        : positivo
        ? 'SUPERÁVIT'
        : 'DÉFICIT';

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Recaudado vs gastos hechos',
            subtitle: 'Gasto ordinario del período',
            trailing: StatusPill(
              label: etiquetaBalance,
              color: sinGastos ? p.inkMuted : colorBalance,
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final recaudado = _DatoComparacion(
                icon: Icons.payments_outlined,
                label: 'Recaudado',
                value: formatearPrecio(metricas.montoRecaudado),
                color: p.success,
              );
              final gasto = _DatoComparacion(
                icon: Icons.receipt_long_outlined,
                label: 'Gastos hechos',
                value: formatearPrecio(gastos),
                color: p.primaryDeep,
              );

              if (constraints.maxWidth >= 520) {
                return Row(
                  children: [
                    Expanded(child: recaudado),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: gasto),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  recaudado,
                  const SizedBox(height: AppSpacing.md),
                  gasto,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          if (sinGastos)
            Text(
              'Sin gastos ordinarios registrados para este período.',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            )
          else ...[
            Row(
              children: [
                Text(
                  'Cobertura de gastos',
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const Spacer(),
                Text(
                  '${cobertura.toStringAsFixed(1).replaceAll('.', ',')}%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorBalance,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: barra,
                minHeight: 10,
                backgroundColor: p.border.withValues(alpha: 0.5),
                valueColor: AlwaysStoppedAnimation<Color>(colorBalance),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  positivo
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 18,
                  color: colorBalance,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  positivo ? 'Superávit' : 'Déficit',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorBalance,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  formatearPrecio(balance.abs()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DatoComparacion extends StatelessWidget {
  const _DatoComparacion({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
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

class _CardDonut extends StatelessWidget {
  const _CardDonut({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final porcentaje = metricas.porcentajePagado.clamp(0, 100).toDouble();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Unidades pagadas',
            subtitle: 'Cobertura del gasto común del período',
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              DonutChart(
                size: 150,
                segmentos: [
                  DonutSegmento(
                    etiqueta: 'Pagadas',
                    valor: metricas.unidadesPagadas.toDouble(),
                    color: p.success,
                  ),
                  DonutSegmento(
                    etiqueta: 'Pendientes',
                    valor: metricas.unidadesPendientes.toDouble(),
                    color: p.border,
                  ),
                ],
                centro: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${porcentaje.toStringAsFixed(1).replaceAll('.', ',')}%',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'pagado',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DonutLegend(
                      segmentos: [
                        DonutSegmento(
                          etiqueta: 'Pagadas',
                          valor: metricas.unidadesPagadas.toDouble(),
                          color: p.success,
                        ),
                        DonutSegmento(
                          etiqueta: 'Pendientes',
                          valor: metricas.unidadesPendientes.toDouble(),
                          color: p.border,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Total: ${metricas.totalUnidades}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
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

class _CardRecaudacion extends StatelessWidget {
  const _CardRecaudacion({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Dinero recaudado',
            subtitle: 'Últimos períodos mensuales',
            trailing: StatusPill(
              label: 'RECAUDACIÓN',
              color: p.success,
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Período ${_capitalizar(metricas.periodoNombre ?? '')}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatearPrecio(metricas.montoRecaudado)} recaudados',
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          LineChart(
            altura: 210,
            claveSeleccionada: metricas.periodoSeleccionado,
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
        ],
      ),
    );
  }
}

class _SinPeriodos extends StatelessWidget {
  const _SinPeriodos({required this.metricas});

  final MetricasGastoComun metricas;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Icon(
            Icons.insights_rounded,
            size: 48,
            color: context.palette.primary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Aún no hay boletas generadas',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Cuando generes el primer período de gasto común, aquí aparecerán '
            'las métricas de pago y recaudación. El proyecto tiene '
            '${metricas.totalUnidades} unidad(es).',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.palette.inkMuted),
          ),
        ],
      ),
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
