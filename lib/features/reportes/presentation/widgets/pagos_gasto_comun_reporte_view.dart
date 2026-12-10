import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import '../bloc/reportes_diarios_bloc.dart';

/// Subcategoría "Pagos de gastos comunes" del módulo Reportes.
class PagosGastoComunReporteView extends StatelessWidget {
  const PagosGastoComunReporteView({super.key});

  @override
  Widget build(BuildContext context) {
    final exportando = context.select(
      (ReportesDiariosBloc bloc) => bloc.state.exportandoPagos,
    );
    final diaCorte = context.select(
      (ConfiguracionGastoComunBloc bloc) =>
          bloc.state.configuracion?.diaCorte ?? 27,
    );

    return TarjetaPagosGastoComun(
      exportando: exportando,
      diaCorte: diaCorte,
      onExportar: (mes) => context.read<ReportesDiariosBloc>().add(
        PagosGastoComunExportados(mes),
      ),
    );
  }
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
  final ValueChanged<DateTime> onExportar;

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
                      'PDF con los pagos aprobados del período, del más '
                      'antiguo al más reciente.',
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
                    helperText: _rango(seleccionado),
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
                    : () => widget.onExportar(seleccionado),
                icon: widget.exportando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: Text(
                  widget.exportando ? 'Exportando...' : 'Exportar PDF',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
