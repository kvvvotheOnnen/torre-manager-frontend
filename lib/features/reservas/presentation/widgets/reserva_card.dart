import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/reserva.dart';
import '../utils/fecha_reserva.dart';
import 'estado_reserva_visual.dart';

class ReservaCard extends StatelessWidget {
  const ReservaCard({
    super.key,
    required this.reserva,
    required this.onTap,
    this.mostrarSolicitante = false,
    this.procesando = false,
  });

  final Reserva reserva;
  final VoidCallback onTap;
  final bool mostrarSolicitante;
  final bool procesando;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = colorEstadoReservaDe(context, reserva);

    return GlassCard(
      onTap: procesando ? null : onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: AppRadii.mdAll,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(Icons.event_available_rounded, color: color),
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
                        reserva.espacioNombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusPill(
                      label: etiquetaEstadoReserva(reserva),
                      color: color,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  fechaLargaReserva(reserva.fecha),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _Dato(
                      icono: Icons.home_work_outlined,
                      texto: reserva.unidadIdentificador,
                    ),
                    _Dato(
                      icono: Icons.groups_outlined,
                      texto: '${reserva.cantidadPersonas} personas',
                    ),
                    if (mostrarSolicitante)
                      _Dato(
                        icono: Icons.person_outline_rounded,
                        texto: reserva.solicitanteNombre,
                      ),
                    if (reserva.monto != null && reserva.monto! > 0)
                      _Dato(
                        icono: Icons.payments_outlined,
                        texto: formatearPrecio(reserva.monto!),
                      ),
                    if (reserva.estadoPagoEtiqueta != null)
                      _Dato(
                        icono: Icons.receipt_long_outlined,
                        texto: reserva.estadoPagoEtiqueta!,
                      ),
                  ],
                ),
                if (reserva.estado == EstadoReserva.rechazada &&
                    reserva.motivoRechazo != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    reserva.motivoRechazo!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.danger,
                    ),
                  ),
                ],
                if (reserva.estado == EstadoReserva.cancelada) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Reserva cancelada por el residente.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
                if (reserva.estado == EstadoReserva.expirada) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'El plazo de pago venció y el día fue liberado.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.danger,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (procesando)
            const Padding(
              padding: EdgeInsets.only(left: AppSpacing.sm),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Icon(Icons.chevron_right_rounded, color: p.inkMuted),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 14, color: p.inkMuted),
        const SizedBox(width: 4),
        Text(
          texto,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: p.inkMuted),
        ),
      ],
    );
  }
}
