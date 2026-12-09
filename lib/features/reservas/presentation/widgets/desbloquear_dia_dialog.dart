import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/bloqueo_reserva.dart';
import '../utils/fecha_reserva.dart';

class DesbloquearDiaDialog {
  const DesbloquearDiaDialog._();

  static Future<bool> mostrar(
    BuildContext context, {
    required BloqueoReserva bloqueo,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) {
        final p = context.palette;
        return AlertDialog(
          title: const Text('Desbloquear día'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${bloqueo.espacioNombre} · '
                '${fechaCortaReserva(bloqueo.fecha)}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                bloqueo.motivo,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Al desbloquear, el día volverá a estar disponible para '
                'reservas.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(Icons.lock_open_rounded),
              label: const Text('Desbloquear'),
            ),
          ],
        );
      },
    );

    return resultado ?? false;
  }
}
