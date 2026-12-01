import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/metricas_gasto_comun.dart';
import '../../domain/entities/punto_recaudacion_gasto_comun.dart';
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
              SizedBox(
                width: 150,
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size.square(150),
                      painter: _DonutPainter(
                        porcentaje: porcentaje,
                        color: p.success,
                        background: p.border,
                      ),
                    ),
                    Column(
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
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Leyenda(
                      color: p.success,
                      label: 'Pagadas',
                      value: '${metricas.unidadesPagadas}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _Leyenda(
                      color: p.border,
                      label: 'Pendientes',
                      value: '${metricas.unidadesPendientes}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _Leyenda(
                      color: p.primary,
                      label: 'Total',
                      value: '${metricas.totalUnidades}',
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

class _Leyenda extends StatelessWidget {
  const _Leyenda({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: theme.textTheme.bodySmall)),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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
          SizedBox(
            height: 210,
            child: _BarrasRecaudacion(
              puntos: metricas.recaudacion,
              periodoSeleccionado: metricas.periodoSeleccionado,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarrasRecaudacion extends StatelessWidget {
  const _BarrasRecaudacion({
    required this.puntos,
    required this.periodoSeleccionado,
  });

  final List<PuntoRecaudacionGastoComun> puntos;
  final String? periodoSeleccionado;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final maximo = puntos.fold<int>(
      0,
      (actual, punto) => math.max(actual, punto.montoRecaudado),
    );

    if (puntos.isEmpty) {
      return Center(
        child: Text(
          'Sin datos de recaudación.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: p.inkMuted),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: puntos
          .map(
            (punto) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Tooltip(
                  message:
                      '${_capitalizar(punto.nombre)}: ${formatearPrecio(punto.montoRecaudado)}',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        _montoCompacto(punto.montoRecaudado),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: maximo == 0
                            ? 4
                            : 8 + (140 * punto.montoRecaudado / maximo),
                        decoration: BoxDecoration(
                          color: punto.periodo == periodoSeleccionado
                              ? p.primary
                              : p.primary.withValues(alpha: 0.3),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _mesCorto(punto.nombre),
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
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

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.porcentaje,
    required this.color,
    required this.background,
  });

  final double porcentaje;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = (size.shortestSide - 18) / 2;
    final rect = Rect.fromCircle(center: centro, radius: radio);
    final base = Paint()
      ..color = background
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, base);

    final progreso = (porcentaje / 100).clamp(0.0, 1.0);
    if (progreso <= 0) return;

    final pintura = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progreso, false, pintura);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.porcentaje != porcentaje ||
        oldDelegate.color != color ||
        oldDelegate.background != background;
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
