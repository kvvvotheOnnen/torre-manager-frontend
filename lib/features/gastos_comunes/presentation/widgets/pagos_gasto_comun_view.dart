import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/pago_gasto_comun.dart';

class PagosGastoComunView extends StatelessWidget {
  const PagosGastoComunView({super.key, required this.pagos});

  final List<PagoGastoComun> pagos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Pagos realizados',
          subtitle: 'Últimos intentos y pagos confirmados',
        ),
        const SizedBox(height: AppSpacing.sm),
        ...pagos.map((pago) => _PagoCard(pago: pago)),
      ],
    );
  }
}

class _PagoCard extends StatelessWidget {
  const _PagoCard({required this.pago});

  final PagoGastoComun pago;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = pago.aprobado
        ? p.success
        : pago.rechazado
        ? p.danger
        : p.accent;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              pago.aprobado
                  ? Icons.check_circle_outline_rounded
                  : pago.rechazado
                  ? Icons.cancel_outlined
                  : Icons.hourglass_empty_rounded,
              color: color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pago.periodoNombre} · ${pago.unidadIdentificador}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${_fechaHora(pago.pagadoEn ?? pago.creadoEn)} · '
                    '${pago.estado.toUpperCase()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatearPrecio(pago.monto),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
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
