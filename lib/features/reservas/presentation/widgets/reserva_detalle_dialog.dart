import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/reserva.dart';
import '../utils/fecha_reserva.dart';
import 'estado_reserva_visual.dart';

enum AccionReservaDetalle { aprobar, rechazar, cancelar, pagar }

class ReservaDetalleDialog {
  const ReservaDetalleDialog._();

  static Future<AccionReservaDetalle?> mostrar(
    BuildContext context, {
    required Reserva reserva,
    required bool esGestor,
    required bool procesando,
  }) {
    return showDialog<AccionReservaDetalle>(
      context: context,
      builder: (context) => _ReservaDetalle(
        reserva: reserva,
        esGestor: esGestor,
        procesando: procesando,
      ),
    );
  }
}

class _ReservaDetalle extends StatelessWidget {
  const _ReservaDetalle({
    required this.reserva,
    required this.esGestor,
    required this.procesando,
  });

  final Reserva reserva;
  final bool esGestor;
  final bool procesando;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = colorEstadoReservaDe(context, reserva);
    final puedeAprobar =
        esGestor && reserva.estado == EstadoReserva.pendiente && !procesando;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: AppRadii.mdAll,
                    ),
                    child: Icon(Icons.event_available_rounded, color: color),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reserva.espacioNombre,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          fechaLargaReserva(reserva.fecha),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: p.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: etiquetaEstadoReserva(reserva),
                    color: color,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(height: 1, color: p.border),
              const SizedBox(height: AppSpacing.md),
              _FilaDetalle(
                icono: Icons.home_work_outlined,
                etiqueta: 'Unidad',
                valor: reserva.unidadIdentificador,
              ),
              _FilaDetalle(
                icono: Icons.groups_outlined,
                etiqueta: 'Personas',
                valor: '${reserva.cantidadPersonas}',
              ),
              _FilaDetalle(
                icono: Icons.person_outline_rounded,
                etiqueta: 'Responsable',
                valor: reserva.nombreResponsable,
              ),
              _FilaDetalle(
                icono: Icons.account_circle_outlined,
                etiqueta: 'Solicitante',
                valor: reserva.esPropia
                    ? '${reserva.solicitanteNombre} (tú)'
                    : reserva.solicitanteNombre,
              ),
              _FilaDetalle(
                icono: Icons.notes_rounded,
                etiqueta: 'Motivo',
                valor: reserva.motivo,
              ),
              if (reserva.monto != null)
                _FilaDetalle(
                  icono: Icons.payments_outlined,
                  etiqueta: 'Monto',
                  valor: reserva.monto! > 0
                      ? formatearPrecio(reserva.monto!)
                      : 'Sin cobro',
                ),
              if (reserva.estadoPagoEtiqueta != null)
                _FilaDetalle(
                  icono: Icons.receipt_long_outlined,
                  etiqueta: 'Pago',
                  valor: reserva.estadoPagoEtiqueta!,
                  color: reserva.puedePagar ? p.danger : null,
                ),
              if (reserva.pagoExpiraEn != null && reserva.puedePagar)
                _FilaDetalle(
                  icono: Icons.timer_outlined,
                  etiqueta: 'Pagar antes de',
                  valor: fechaCortaHoraReserva(reserva.pagoExpiraEn!),
                  color: p.danger,
                ),
              if (reserva.estado == EstadoReserva.rechazada &&
                  reserva.motivoRechazo != null)
                _FilaDetalle(
                  icono: Icons.info_outline_rounded,
                  etiqueta: 'Motivo del rechazo',
                  valor: reserva.motivoRechazo!,
                  color: p.danger,
                ),
              if (reserva.decididoPorNombre != null)
                _FilaDetalle(
                  icono: Icons.verified_outlined,
                  etiqueta: 'Gestión',
                  valor: reserva.decididoPorNombre!,
                ),
              if (reserva.creadoEn != null)
                _FilaDetalle(
                  icono: Icons.schedule_rounded,
                  etiqueta: 'Solicitada',
                  valor: fechaLargaReserva(reserva.creadoEn!),
                ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  TextButton(
                    onPressed: procesando
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cerrar'),
                  ),
                  if (reserva.puedePagar)
                    FilledButton.icon(
                      onPressed: procesando
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(AccionReservaDetalle.pagar),
                      icon: const Icon(Icons.payment_rounded),
                      label: const Text('Pagar reserva'),
                    ),
                  if (reserva.puedeCancelar)
                    OutlinedButton.icon(
                      onPressed: procesando
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(AccionReservaDetalle.cancelar),
                      icon: const Icon(Icons.event_busy_rounded),
                      label: const Text('Cancelar reserva'),
                    ),
                  if (puedeAprobar)
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(AccionReservaDetalle.rechazar),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Rechazar'),
                    ),
                  if (puedeAprobar)
                    FilledButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(AccionReservaDetalle.aprobar),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Aprobar'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaDetalle extends StatelessWidget {
  const _FilaDetalle({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.color,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tono = color ?? p.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: p.inkMuted),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 120,
            child: Text(
              etiqueta,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: tono),
            ),
          ),
        ],
      ),
    );
  }
}
