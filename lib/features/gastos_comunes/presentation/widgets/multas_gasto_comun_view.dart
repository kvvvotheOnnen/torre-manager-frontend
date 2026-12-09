import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/buscador_unidad.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/multa_unidad.dart';
import '../../domain/entities/unidad_multa.dart';
import '../bloc/multas_gasto_comun_bloc.dart';

class MultasGastoComunView extends StatefulWidget {
  const MultasGastoComunView({super.key});

  @override
  State<MultasGastoComunView> createState() => _MultasGastoComunViewState();
}

class _MultasGastoComunViewState extends State<MultasGastoComunView> {
  final _formKey = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final _motivo = TextEditingController();
  UnidadMulta? _unidad;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MultasGastoComunBloc>().add(const MultasSolicitadas());
    });
  }

  @override
  void dispose() {
    _monto.dispose();
    _motivo.dispose();
    super.dispose();
  }

  int? get _montoValor {
    final digitos = _monto.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return null;
    return int.tryParse(digitos);
  }

  void _limpiarFormulario() {
    _formKey.currentState?.reset();
    _monto.clear();
    _motivo.clear();
    setState(() => _unidad = null);
  }

  void _registrar() {
    if (!_formKey.currentState!.validate()) return;

    final unidad = _unidad;
    final monto = _montoValor;
    if (unidad == null || monto == null) return;

    context.read<MultasGastoComunBloc>().add(
      MultaCreada(
        unidadPrincipalId: unidad.id,
        monto: monto,
        motivo: _motivo.text.trim(),
      ),
    );
  }

  Future<void> _confirmarEliminacion(MultaUnidad multa) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar multa'),
        content: Text(
          'Se eliminará la multa de ${formatearPrecio(multa.monto)} de la '
          'unidad ${multa.etiquetaUnidad}. La acción queda registrada en el '
          'historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      context.read<MultasGastoComunBloc>().add(MultaEliminada(multa.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MultasGastoComunBloc, MultasGastoComunState>(
      listenWhen: (previous, current) => current.mensaje != previous.mensaje,
      listener: (context, state) {
        final mensaje = state.mensaje;
        if (mensaje == null) return;

        if (mensaje.contains('registrada correctamente')) {
          _limpiarFormulario();
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(mensaje)));
        context.read<MultasGastoComunBloc>().add(
          const MensajeMultasConsumido(),
        );
      },
      builder: (context, state) {
        if (state.cargando && state.multas.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FormularioMulta(
              formKey: _formKey,
              unidades: state.unidades,
              unidad: _unidad,
              monto: _monto,
              motivo: _motivo,
              guardando: state.guardando,
              onUnidadSeleccionada: (unidad) =>
                  setState(() => _unidad = unidad),
              onRegistrar: _registrar,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (state.multas.isEmpty)
              const AppEmptyState(
                icon: Icons.gavel_rounded,
                title: 'Sin multas activas',
                message:
                    'Las multas que registres aparecerán aquí y se cobrarán '
                    'en la próxima boleta de gasto común de la unidad.',
              )
            else
              ...state.multas.map(
                (multa) => _TarjetaMulta(
                  multa: multa,
                  onEliminar: multa.pendiente && !state.guardando
                      ? () => _confirmarEliminacion(multa)
                      : null,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FormularioMulta extends StatelessWidget {
  const _FormularioMulta({
    required this.formKey,
    required this.unidades,
    required this.unidad,
    required this.monto,
    required this.motivo,
    required this.guardando,
    required this.onUnidadSeleccionada,
    required this.onRegistrar,
  });

  final GlobalKey<FormState> formKey;
  final List<UnidadMulta> unidades;
  final UnidadMulta? unidad;
  final TextEditingController monto;
  final TextEditingController motivo;
  final bool guardando;
  final ValueChanged<UnidadMulta?> onUnidadSeleccionada;
  final VoidCallback onRegistrar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Registrar multa a una unidad',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'La multa se sumará al gasto común de la unidad en la próxima '
              'boleta generada.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.palette.inkMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            BuscadorUnidad<UnidadMulta>(
              items: unidades,
              seleccionado: unidad,
              onSeleccionado: onUnidadSeleccionada,
              etiqueta: (item) => item.etiqueta,
              textoBusqueda: (item) =>
                  '${item.identificador} ${item.agrupacion ?? ''}',
              label: 'Unidad',
              hint: 'Escribe la torre o el número de unidad',
              loadingMessage: 'Cargando unidades...',
              emptyMessage: 'Sin unidades coincidentes',
              contadorSuffix: 'unidades disponibles',
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: monto,
              keyboardType: TextInputType.number,
              inputFormatters: const [FormateadorPrecio()],
              decoration: const InputDecoration(
                labelText: 'Monto de la multa (CLP)',
                prefixIcon: Icon(Icons.attach_money_rounded),
                hintText: '30.000',
              ),
              validator: (_) {
                final valor = int.tryParse(
                  monto.text.replaceAll(RegExp(r'[^0-9]'), ''),
                );
                if (valor == null || valor <= 0) {
                  return 'Ingresa un monto mayor a cero.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: motivo,
              maxLength: 255,
              decoration: const InputDecoration(
                labelText: 'Motivo de la multa',
                prefixIcon: Icon(Icons.description_outlined),
                hintText: 'Ej: Ruidos molestos',
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Ingresa el motivo de la multa.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: guardando ? null : onRegistrar,
                icon: guardando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_rounded),
                label: Text(guardando ? 'Guardando...' : 'Registrar multa'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaMulta extends StatelessWidget {
  const _TarjetaMulta({required this.multa, required this.onEliminar});

  final MultaUnidad multa;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final color = multa.pendiente ? p.accent : p.success;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppRadii.mdAll,
              ),
              child: Icon(Icons.gavel_rounded, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          multa.etiquetaUnidad,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        formatearPrecio(multa.monto),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    multa.motivo,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${multa.creadoPor ?? 'Administrador'} · '
                    '${_fecha(multa.creadoEn)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: multa.estado.toUpperCase(),
              color: color,
              compact: true,
            ),
            IconButton(
              tooltip: 'Eliminar multa',
              onPressed: onEliminar,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }

  String _fecha(DateTime? fecha) {
    if (fecha == null) return 'Sin fecha';
    final local = fecha.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year}';
  }
}
