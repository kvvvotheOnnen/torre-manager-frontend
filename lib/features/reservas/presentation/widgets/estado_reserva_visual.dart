import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/estado_dia.dart';
import '../../domain/entities/reserva.dart';

Color colorEstadoReserva(BuildContext context, EstadoReserva estado) {
  final p = context.palette;
  return switch (estado) {
    EstadoReserva.pendiente => p.accent,
    EstadoReserva.aprobada => p.success,
    EstadoReserva.rechazada => p.danger,
    EstadoReserva.cancelada => p.inkMuted,
    EstadoReserva.expirada => p.inkMuted,
  };
}

String etiquetaEstadoReserva(Reserva reserva) {
  if (reserva.estado != EstadoReserva.aprobada) {
    return reserva.estadoEtiqueta;
  }

  return switch (reserva.estadoPago) {
    EstadoPagoReserva.pendiente || EstadoPagoReserva.rechazado =>
      'Aprobada con pago pendiente',
    EstadoPagoReserva.aprobado => 'Pagada',
    EstadoPagoReserva.expirado || null => reserva.estadoEtiqueta,
  };
}

Color colorEstadoReservaDe(BuildContext context, Reserva reserva) {
  if (reserva.estado == EstadoReserva.aprobada) {
    return switch (reserva.estadoPago) {
      EstadoPagoReserva.pendiente || EstadoPagoReserva.rechazado =>
        context.palette.accent,
      EstadoPagoReserva.aprobado => context.palette.success,
      EstadoPagoReserva.expirado || null => colorEstadoReserva(
        context,
        reserva.estado,
      ),
    };
  }

  return colorEstadoReserva(context, reserva.estado);
}

Color colorEstadoDia(BuildContext context, EstadoDia estado) {
  final p = context.palette;
  return switch (estado) {
    EstadoDia.disponible => p.surface,
    EstadoDia.pendiente => p.accent,
    EstadoDia.ocupado => p.danger,
    EstadoDia.propio => p.success,
    EstadoDia.pasado => p.inkMuted,
    EstadoDia.bloqueado => p.inkMuted,
  };
}

IconData iconoEstadoDia(EstadoDia estado) {
  return switch (estado) {
    EstadoDia.disponible => Icons.event_available_outlined,
    EstadoDia.pendiente => Icons.hourglass_top_rounded,
    EstadoDia.ocupado => Icons.block_rounded,
    EstadoDia.propio => Icons.check_circle_outline_rounded,
    EstadoDia.pasado => Icons.event_busy_rounded,
    EstadoDia.bloqueado => Icons.lock_outline_rounded,
  };
}

class LeyendaCalendario extends StatelessWidget {
  const LeyendaCalendario({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final estado in EstadoDia.values.where(
          (estado) =>
              estado != EstadoDia.pasado && estado != EstadoDia.bloqueado,
        ))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: colorEstadoDia(context, estado).withValues(
                    alpha: estado == EstadoDia.disponible ? 1 : 0.85,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: context.palette.border),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                estado.etiqueta,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: context.palette.inkMuted,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
