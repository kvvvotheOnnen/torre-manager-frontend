import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_telefono.dart';
import '../../../../core/utils/rut_validator.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/empleado.dart';

class TarjetaEmpleado extends StatelessWidget {
  const TarjetaEmpleado({
    super.key,
    required this.empleado,
    required this.ocupado,
    required this.onEliminar,
  });

  final Empleado empleado;
  final bool ocupado;
  final VoidCallback onEliminar;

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
              child: Icon(Icons.cleaning_services_outlined, color: p.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    empleado.nombreCompleto,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'RUT ${RutValidator.formatear(empleado.rut)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _dato(context, 'Ocupación', empleado.ocupacion),
                      _dato(
                        context,
                        'Teléfono',
                        formatearTelefono(empleado.telefono),
                      ),
                      _dato(
                        context,
                        'Emergencia',
                        formatearTelefono(empleado.telefonoEmergencia),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Eliminar trabajador',
              onPressed: ocupado ? null : onEliminar,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dato(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: context.palette.inkMuted,
          ),
        ),
        Text(value, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
