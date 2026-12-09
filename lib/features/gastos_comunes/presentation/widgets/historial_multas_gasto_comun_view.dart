import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/multa_unidad.dart';
import '../bloc/multas_gasto_comun_bloc.dart';

class HistorialMultasGastoComunView extends StatefulWidget {
  const HistorialMultasGastoComunView({super.key});

  @override
  State<HistorialMultasGastoComunView> createState() =>
      _HistorialMultasGastoComunViewState();
}

class _HistorialMultasGastoComunViewState
    extends State<HistorialMultasGastoComunView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MultasGastoComunBloc>().add(
        const HistorialMultasSolicitado(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultasGastoComunBloc, MultasGastoComunState>(
      builder: (context, state) {
        if (state.cargandoHistorial && state.historial.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.historial.isEmpty) {
          return AppEmptyState(
            icon: Icons.history_rounded,
            title: 'Sin multas registradas',
            message:
                'Las multas creadas y eliminadas quedarán registradas aquí '
                'con la unidad y el administrador que las gestionó.',
            actionLabel: 'Actualizar',
            onAction: () => context.read<MultasGastoComunBloc>().add(
              const HistorialMultasSolicitado(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: state.historial
              .map((multa) => _TarjetaHistorialMulta(multa: multa))
              .toList(),
        );
      },
    );
  }
}

class _TarjetaHistorialMulta extends StatelessWidget {
  const _TarjetaHistorialMulta({required this.multa});

  final MultaUnidad multa;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final color = multa.eliminada
        ? p.danger
        : multa.pagada
        ? p.success
        : p.accent;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(
                    multa.eliminada
                        ? Icons.delete_outline_rounded
                        : Icons.gavel_rounded,
                    color: color,
                  ),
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
                      Text(multa.motivo, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Creada por ${multa.creadoPor ?? 'Administrador'} · '
                        '${_fechaHora(multa.creadoEn)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                      if (multa.eliminada)
                        Text(
                          'Eliminada por ${multa.eliminadaPor ?? 'Administrador'} · '
                          '${_fechaHora(multa.eliminadaEn)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: p.danger,
                          ),
                        ),
                      if (multa.pagada)
                        Text(
                          'Pagada el ${_fechaHora(multa.pagadaEn)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: p.success,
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
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fechaHora(DateTime? fecha) {
    if (fecha == null) return 'Sin fecha';
    final local = fecha.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    final hora = local.hour.toString().padLeft(2, '0');
    final minuto = local.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year} $hora:$minuto';
  }
}
