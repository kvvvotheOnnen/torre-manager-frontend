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
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: p.inkMuted,
                  ),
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
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: p.inkMuted,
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
            child: _LineaRecaudacion(
              puntos: metricas.recaudacion,
              periodoSeleccionado: metricas.periodoSeleccionado,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineaRecaudacion extends StatelessWidget {
  const _LineaRecaudacion({
    required this.puntos,
    required this.periodoSeleccionado,
  });

  final List<PuntoRecaudacionGastoComun> puntos;
  final String? periodoSeleccionado;

  static const double _paddingTop = 28;
  static const double _paddingBottom = 24;
  static const double _paddingHorizontal = 8;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    if (puntos.isEmpty) {
      return Center(
        child: Text(
          'Sin datos de recaudación.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: p.inkMuted),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth;
        final alto = constraints.maxHeight;
        final anchoContenido = math.max(ancho, puntos.length * 72.0);
        final area = Rect.fromLTRB(
          _paddingHorizontal,
          _paddingTop,
          anchoContenido - _paddingHorizontal,
          alto - _paddingBottom,
        );
        final maximo = puntos.fold<int>(
          0,
          (actual, punto) => math.max(actual, punto.montoRecaudado),
        );
        final divisor = maximo == 0 ? 1 : maximo;
        final puntosGrafico = <Offset>[];

        for (var i = 0; i < puntos.length; i++) {
          final x = puntos.length == 1
              ? area.center.dx
              : area.left + (area.width * i / (puntos.length - 1));
          final y =
              area.bottom - (puntos[i].montoRecaudado / divisor) * area.height;
          puntosGrafico.add(Offset(x, y));
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: anchoContenido,
            height: alto,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LineaRecaudacionPainter(
                      puntos: puntosGrafico,
                      periodoSeleccionado: periodoSeleccionado,
                      puntosData: puntos,
                      area: area,
                      lineColor: p.primary,
                      accentColor: p.accent,
                      gridColor: p.border,
                      fillStart: p.primary.withValues(alpha: 0.24),
                      fillEnd: p.primary.withValues(alpha: 0),
                    ),
                  ),
                ),
                for (var i = 0; i < puntos.length; i++) ...[
                  Positioned(
                    left: (puntosGrafico[i].dx - 40).clamp(
                      0.0,
                      anchoContenido - 80,
                    ),
                    top: (puntosGrafico[i].dy - 22).clamp(0.0, alto - 24),
                    width: 80,
                    child: Text(
                      _montoCompacto(puntos[i].montoRecaudado),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  Positioned(
                    left: (puntosGrafico[i].dx - 30).clamp(
                      0.0,
                      anchoContenido - 60,
                    ),
                    top: alto - _paddingBottom + 4,
                    width: 60,
                    child: Text(
                      _mesCorto(puntos[i].nombre),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  Positioned(
                    left: puntosGrafico[i].dx - 16,
                    top: puntosGrafico[i].dy - 16,
                    width: 32,
                    height: 32,
                    child: Tooltip(
                      message:
                          '${_capitalizar(puntos[i].nombre)}: ${formatearPrecio(puntos[i].montoRecaudado)}',
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LineaRecaudacionPainter extends CustomPainter {
  const _LineaRecaudacionPainter({
    required this.puntos,
    required this.periodoSeleccionado,
    required this.puntosData,
    required this.area,
    required this.lineColor,
    required this.accentColor,
    required this.gridColor,
    required this.fillStart,
    required this.fillEnd,
  });

  final List<Offset> puntos;
  final String? periodoSeleccionado;
  final List<PuntoRecaudacionGastoComun> puntosData;
  final Rect area;
  final Color lineColor;
  final Color accentColor;
  final Color gridColor;
  final Color fillStart;
  final Color fillEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;

    for (var i = 0; i <= 3; i++) {
      final y = area.top + area.height * i / 3;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), gridPaint);
    }

    final linea = _construirLinea();

    final areaPath = Path.from(linea)
      ..lineTo(puntos.last.dx, area.bottom)
      ..lineTo(puntos.first.dx, area.bottom)
      ..close();

    final relleno = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillStart, fillEnd],
      ).createShader(area);
    canvas.drawPath(areaPath, relleno);

    final lineaPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linea, lineaPaint);

    for (var i = 0; i < puntos.length; i++) {
      final seleccionado = puntosData[i].periodo == periodoSeleccionado;
      if (seleccionado) {
        canvas.drawCircle(
          puntos[i],
          8,
          Paint()..color = accentColor.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(
        puntos[i],
        seleccionado ? 5 : 4,
        Paint()..color = lineColor,
      );
      canvas.drawCircle(
        puntos[i],
        seleccionado ? 2.5 : 2,
        Paint()..color = Colors.white,
      );
    }
  }

  Path _construirLinea() {
    final path = Path();

    if (puntos.length == 1) {
      final y = puntos.first.dy;
      path
        ..moveTo(area.left, y)
        ..lineTo(area.right, y);
      return path;
    }

    path.moveTo(puntos.first.dx, puntos.first.dy);

    for (var i = 0; i < puntos.length - 1; i++) {
      final actual = puntos[i];
      final siguiente = puntos[i + 1];
      final medioX = (actual.dx + siguiente.dx) / 2;

      path.cubicTo(
        medioX,
        actual.dy,
        medioX,
        siguiente.dy,
        siguiente.dx,
        siguiente.dy,
      );
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant _LineaRecaudacionPainter oldDelegate) {
    return true;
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
