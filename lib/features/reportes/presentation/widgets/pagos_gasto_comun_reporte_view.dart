import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import '../../domain/entities/reporte_pagos_guardado.dart';
import '../bloc/reportes_diarios_bloc.dart';

/// Subcategoría "Pagos de gastos comunes" del módulo Reportes: exportación
/// al vuelo y lista de los PDF guardados automáticamente.
class PagosGastoComunReporteView extends StatefulWidget {
  const PagosGastoComunReporteView({super.key});

  @override
  State<PagosGastoComunReporteView> createState() =>
      _PagosGastoComunReporteViewState();
}

class _PagosGastoComunReporteViewState
    extends State<PagosGastoComunReporteView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReportesDiariosBloc>().add(
        const PagosGuardadosSolicitados(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final exportando = context.select(
      (ReportesDiariosBloc bloc) => bloc.state.exportandoPagos,
    );
    final diaCorte = context.select(
      (ConfiguracionGastoComunBloc bloc) =>
          bloc.state.configuracion?.diaCorte ?? 27,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TarjetaPagosGastoComun(
          exportando: exportando,
          diaCorte: diaCorte,
          onExportar: (mes, parcial) => context.read<ReportesDiariosBloc>().add(
            PagosGastoComunExportados(mes, parcial: parcial),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const ReportesPagosGuardadosSeccion(),
      ],
    );
  }
}

/// PDF diarios y mensuales generados solos cada noche (00:20).
class ReportesPagosGuardadosSeccion extends StatefulWidget {
  const ReportesPagosGuardadosSeccion({super.key});

  @override
  State<ReportesPagosGuardadosSeccion> createState() =>
      _ReportesPagosGuardadosSeccionState();
}

class _ReportesPagosGuardadosSeccionState
    extends State<ReportesPagosGuardadosSeccion> {
  TipoReportePagos _tipo = TipoReportePagos.mensual;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<ReportesDiariosBloc>().state;
    final reportes = state.pagosGuardados
        .where((reporte) => reporte.tipo == _tipo)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Reportes guardados',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SegmentedButton<TipoReportePagos>(
              segments: const [
                ButtonSegment(
                  value: TipoReportePagos.mensual,
                  label: Text('Mensuales'),
                ),
                ButtonSegment(
                  value: TipoReportePagos.diario,
                  label: Text('Diarios'),
                ),
              ],
              selected: {_tipo},
              showSelectedIcon: false,
              onSelectionChanged: (seleccion) =>
                  setState(() => _tipo = seleccion.first),
            ),
            IconButton(
              tooltip: 'Actualizar',
              onPressed: state.cargandoGuardados
                  ? null
                  : () => context.read<ReportesDiariosBloc>().add(
                      const PagosGuardadosSolicitados(),
                    ),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.cargandoGuardados && state.pagosGuardados.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (reportes.isEmpty)
          AppEmptyState(
            icon: Icons.folder_open_outlined,
            title: _tipo == TipoReportePagos.mensual
                ? 'Sin reportes mensuales'
                : 'Sin reportes diarios',
            message: _tipo == TipoReportePagos.mensual
                ? 'El reporte mensual se guarda solo a las 00:20 del día de '
                      'corte, al cerrar cada período.'
                : 'El reporte diario de pagos se guarda solo a las 00:20 con '
                      'los pagos del día anterior.',
          )
        else
          ...reportes.map(
            (reporte) => _TarjetaReporteGuardado(
              reporte: reporte,
              descargando: state.descargandoGuardado == reporte.clave,
              onDescargar: () => context.read<ReportesDiariosBloc>().add(
                PagoGuardadoDescargado(reporte),
              ),
            ),
          ),
      ],
    );
  }
}

class _TarjetaReporteGuardado extends StatelessWidget {
  const _TarjetaReporteGuardado({
    required this.reporte,
    required this.descargando,
    required this.onDescargar,
  });

  final ReportePagosGuardado reporte;
  final bool descargando;
  final VoidCallback onDescargar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.success.withValues(alpha: 0.12),
                borderRadius: AppRadii.mdAll,
              ),
              child: Icon(Icons.picture_as_pdf_outlined, color: p.success),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiquetaReportePagos(reporte),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _detalle(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Descargar PDF',
              onPressed: descargando ? null : onDescargar,
              icon: descargando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded),
            ),
          ],
        ),
      ),
    );
  }

  String _detalle() {
    final partes = <String>[];
    final tamano = reporte.tamano;
    if (tamano != null) {
      partes.add('${(tamano / 1024).toStringAsFixed(1)} KB');
    }
    final generado = reporte.generadoEn?.toLocal();
    if (generado != null) {
      String dos(int v) => v.toString().padLeft(2, '0');
      partes.add(
        'Generado ${dos(generado.day)}/${dos(generado.month)}/${generado.year} '
        '${dos(generado.hour)}:${dos(generado.minute)}',
      );
    }
    return partes.isEmpty ? 'Reporte guardado' : partes.join(' · ');
  }
}

const _nombresMeses = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// "Enero 2027" para un mensual; "26/01/2027" para un diario.
String etiquetaReportePagos(ReportePagosGuardado reporte) {
  final partes = reporte.clave.split('-');
  if (reporte.tipo == TipoReportePagos.mensual && partes.length == 2) {
    final mes = int.tryParse(partes[1]) ?? 0;
    if (mes >= 1 && mes <= 12) return '${_nombresMeses[mes - 1]} ${partes[0]}';
  }
  if (partes.length == 3) return '${partes[2]}/${partes[1]}/${partes[0]}';
  return reporte.clave;
}

/// Exporta en PDF los pagos de gasto común de un mes, según el día de corte.
class TarjetaPagosGastoComun extends StatefulWidget {
  const TarjetaPagosGastoComun({
    super.key,
    required this.exportando,
    required this.diaCorte,
    required this.onExportar,
  });

  final bool exportando;
  final int diaCorte;

  /// Recibe el mes y si es el mes en curso (vista previa parcial).
  final void Function(DateTime mes, bool parcial) onExportar;

  @override
  State<TarjetaPagosGastoComun> createState() => TarjetaPagosGastoComunState();
}

class TarjetaPagosGastoComunState extends State<TarjetaPagosGastoComun> {
  static const _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  DateTime? _seleccionado;

  /// Mes cuyo período contiene el día de hoy.
  DateTime get _mesActual {
    final hoy = DateTime.now();
    return hoy.day >= widget.diaCorte
        ? DateTime(hoy.year, hoy.month + 1)
        : DateTime(hoy.year, hoy.month);
  }

  List<DateTime> get _opciones {
    final actual = _mesActual;
    return List.generate(
      24,
      (indice) => DateTime(actual.year, actual.month - indice),
    );
  }

  String _dosDigitos(int valor) => valor.toString().padLeft(2, '0');

  String _rango(DateTime mes) {
    final inicio = DateTime(mes.year, mes.month - 1, widget.diaCorte);
    final fin = DateTime(
      mes.year,
      mes.month,
      widget.diaCorte,
    ).subtract(const Duration(days: 1));
    return 'Del ${_dosDigitos(inicio.day)}/${_dosDigitos(inicio.month)}/${inicio.year} '
        'al ${_dosDigitos(fin.day)}/${_dosDigitos(fin.month)}/${fin.year}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final opciones = _opciones;
    final seleccionado = opciones.contains(_seleccionado)
        ? _seleccionado!
        : opciones.first;
    // El primer mes de la lista es el período en curso; el resto ya cerró.
    final enCurso = seleccionado == opciones.first;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.12),
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(Icons.payments_outlined, color: p.accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pagos de gastos comunes',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Un mes cerrado se descarga desde el reporte guardado. '
                      'El mes en curso solo tiene vista previa parcial.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 280,
                child: DropdownButtonFormField<DateTime>(
                  isExpanded: true,
                  initialValue: seleccionado,
                  decoration: InputDecoration(
                    labelText: 'Período',
                    helperText: enCurso
                        ? '${_rango(seleccionado)} · en curso'
                        : '${_rango(seleccionado)} · cerrado',
                  ),
                  items: [
                    for (final mes in opciones)
                      DropdownMenuItem(
                        value: mes,
                        child: Text(
                          '${_meses[mes.month - 1]} ${mes.year}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (mes) {
                    if (mes != null) setState(() => _seleccionado = mes);
                  },
                ),
              ),
              FilledButton.icon(
                onPressed: widget.exportando
                    ? null
                    : () => widget.onExportar(seleccionado, enCurso),
                icon: widget.exportando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        enCurso
                            ? Icons.visibility_outlined
                            : Icons.download_rounded,
                      ),
                label: Text(
                  widget.exportando
                      ? (enCurso
                            ? 'Generando vista previa...'
                            : 'Descargando...')
                      : (enCurso
                            ? 'Vista previa (parcial)'
                            : 'Descargar reporte'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
