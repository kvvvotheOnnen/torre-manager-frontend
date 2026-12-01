import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/cambio_gasto_comun.dart';
import '../bloc/configuracion_gasto_comun_bloc.dart';

class HistorialGastoComunView extends StatefulWidget {
  const HistorialGastoComunView({super.key});

  @override
  State<HistorialGastoComunView> createState() =>
      _HistorialGastoComunViewState();
}

class _HistorialGastoComunViewState extends State<HistorialGastoComunView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ConfiguracionGastoComunBloc>().add(
        const HistorialSolicitado(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConfiguracionGastoComunBloc, ConfiguracionGastoComunState>(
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
            title: 'Sin cambios registrados',
            message:
                'Cuando guardes la configuración o los totales del período, '
                'el cambio aparecerá aquí.',
            actionLabel: 'Actualizar',
            onAction: () => context.read<ConfiguracionGastoComunBloc>().add(
              const HistorialSolicitado(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: state.historial
              .map((cambio) => _TarjetaCambio(cambio: cambio))
              .toList(),
        );
      },
    );
  }
}

class _TarjetaCambio extends StatelessWidget {
  const _TarjetaCambio({required this.cambio});

  final CambioGastoComun cambio;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.primary.withValues(alpha: 0.1),
                borderRadius: AppRadii.mdAll,
                border: Border.all(color: p.border),
              ),
              child: Icon(
                cambio.tipo == 'periodo'
                    ? Icons.receipt_long_outlined
                    : Icons.tune_rounded,
                color: p.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cambio.resumen,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${cambio.usuario ?? 'Sistema'} · ${_fechaHora(cambio.creadoEn)}',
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
    );
  }

  String _fechaHora(DateTime? fecha) {
    if (fecha == null) return '';
    final local = fecha.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    final hora = local.hour.toString().padLeft(2, '0');
    final minuto = local.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year} $hora:$minuto';
  }
}
