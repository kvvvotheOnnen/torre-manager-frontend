import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/unidad_reporte.dart';
import '../../domain/usecases/generar_historial_gasto_comun_unidad_usecase.dart';
import '../bloc/historial_gasto_comun_unidad_bloc.dart';

const _meses = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', //
  'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

/// Subcategoría "Historial por unidad" del módulo Reportes: vista previa en
/// PDF del historial de gasto común de una unidad, de hasta 36 meses.
class HistorialGastoComunUnidadView extends StatefulWidget {
  const HistorialGastoComunUnidadView({super.key, this.ahora});

  /// Fecha de referencia; por defecto, ahora. Útil en pruebas.
  final DateTime? ahora;

  @override
  State<HistorialGastoComunUnidadView> createState() =>
      _HistorialGastoComunUnidadViewState();
}

class _HistorialGastoComunUnidadViewState
    extends State<HistorialGastoComunUnidadView> {
  static const _maximo = GenerarHistorialGastoComunUnidadUseCase.maximoMeses;

  late final DateTime _mesActual;
  late final List<DateTime> _opciones;
  late DateTime _desde;
  late DateTime _hasta;
  UnidadReporte? _unidad;

  @override
  void initState() {
    super.initState();
    final hoy = widget.ahora ?? DateTime.now();
    _mesActual = DateTime(hoy.year, hoy.month);
    _opciones = [
      for (var i = 0; i < _maximo; i++)
        GenerarHistorialGastoComunUnidadUseCase.mesesAtras(_mesActual, i),
    ];
    _hasta = _mesActual;
    _desde = GenerarHistorialGastoComunUnidadUseCase.mesesAtras(_mesActual, 11);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Siempre se recargan: el proyecto activo pudo cambiar.
      context.read<HistorialGastoComunUnidadBloc>().add(
        const UnidadesHistorialSolicitadas(),
      );
    });
  }

  void _ultimos(int meses) {
    setState(() {
      _hasta = _mesActual;
      _desde = GenerarHistorialGastoComunUnidadUseCase.mesesAtras(
        _mesActual,
        meses - 1,
      );
    });
  }

  int get _mesesElegidos =>
      (_hasta.year - _desde.year) * 12 + _hasta.month - _desde.month + 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return BlocConsumer<
      HistorialGastoComunUnidadBloc,
      HistorialGastoComunUnidadState
    >(
      listenWhen: (previous, current) =>
          current.pdf != previous.pdf || current.mensaje != previous.mensaje,
      listener: (context, state) {
        final pdf = state.pdf;
        if (pdf != null) {
          Printing.sharePdf(
            bytes: pdf,
            filename: state.nombrePdf ?? 'historial-gasto-comun.pdf',
          );
          context.read<HistorialGastoComunUnidadBloc>().add(
            const HistorialPdfConsumido(),
          );
        }

        final mensaje = state.mensaje;
        if (mensaje != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(mensaje)));
          context.read<HistorialGastoComunUnidadBloc>().add(
            const MensajeHistorialConsumido(),
          );
        }
      },
      builder: (context, state) {
        final errorRango = GenerarHistorialGastoComunUnidadUseCase.validar(
          desde: _desde,
          hasta: _hasta,
          hoy: _mesActual,
        );
        final unidad = _unidad;
        final puedeGenerar =
            unidad != null && errorRango == null && !state.generando;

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
                    child: Icon(Icons.history_rounded, color: p.accent),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Historial de gasto común por unidad',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cobros, pagos y deuda de una unidad, hasta los '
                          'últimos $_maximo meses. Es una vista previa: el '
                          'PDF se genera al pedirlo y no se guarda.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: p.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (state.cargandoUnidades && state.unidades.isEmpty)
                const LinearProgressIndicator()
              else if (state.unidadesCargadas && state.unidades.isEmpty)
                Text(
                  'El proyecto aún no tiene unidades.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.inkMuted,
                  ),
                )
              else
                SizedBox(
                  width: 420,
                  child: Autocomplete<UnidadReporte>(
                    displayStringForOption: (unidad) => unidad.etiqueta,
                    optionsBuilder: (valor) {
                      final texto = valor.text.trim().toLowerCase();
                      if (texto.isEmpty) return state.unidades;
                      return state.unidades.where(
                        (u) => u.etiqueta.toLowerCase().contains(texto),
                      );
                    },
                    onSelected: (unidad) => setState(() => _unidad = unidad),
                    fieldViewBuilder:
                        (context, controller, focusNode, onFieldSubmitted) {
                          return TextField(
                            key: const Key('historial-unidad-buscar'),
                            controller: controller,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              labelText: 'Unidad',
                              hintText: 'Busca por torre o número',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                            onChanged: (_) {
                              if (_unidad != null) {
                                setState(() => _unidad = null);
                              }
                            },
                          );
                        },
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final meses in const [12, 24, _maximo])
                    ChoiceChip(
                      label: Text('Últimos $meses meses'),
                      selected: _hasta == _mesActual && _mesesElegidos == meses,
                      onSelected: (_) => _ultimos(meses),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  _SelectorMes(
                    etiqueta: 'Desde',
                    valor: _desde,
                    opciones: _opciones,
                    onChanged: (mes) => setState(() => _desde = mes),
                  ),
                  _SelectorMes(
                    etiqueta: 'Hasta',
                    valor: _hasta,
                    opciones: _opciones,
                    onChanged: (mes) => setState(() => _hasta = mes),
                  ),
                ],
              ),
              if (errorRango != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  errorRango,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.danger),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                key: const Key('historial-unidad-generar'),
                onPressed: puedeGenerar
                    ? () => context.read<HistorialGastoComunUnidadBloc>().add(
                        HistorialUnidadSolicitado(
                          unidad: unidad,
                          desde: _desde,
                          hasta: _hasta,
                        ),
                      )
                    : null,
                icon: state.generando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.visibility_outlined),
                label: Text(
                  state.generando
                      ? 'Generando vista previa...'
                      : 'Generar vista previa',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SelectorMes extends StatelessWidget {
  const _SelectorMes({
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.onChanged,
  });

  final String etiqueta;
  final DateTime valor;
  final List<DateTime> opciones;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: DropdownButtonFormField<DateTime>(
        key: ValueKey('historial-unidad-$etiqueta-$valor'),
        isExpanded: true,
        initialValue: valor,
        decoration: InputDecoration(labelText: etiqueta),
        items: [
          for (final mes in opciones)
            DropdownMenuItem(
              value: mes,
              child: Text('${_meses[mes.month - 1]} ${mes.year}'),
            ),
        ],
        onChanged: (mes) {
          if (mes != null) onChanged(mes);
        },
      ),
    );
  }
}
