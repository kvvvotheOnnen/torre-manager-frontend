import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/utils/rut_validator.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/empleado_historial.dart';

class TarjetaHistorialEmpleado extends StatelessWidget {
  const TarjetaHistorialEmpleado({super.key, required this.registro});

  final EmpleadoHistorial registro;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final color = _color(context);
    final icono = _icono();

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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Icon(icono, color: color),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        registro.accion.etiqueta,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${registro.empleadoNombre} · '
                        '${RutValidator.formatear(registro.empleadoRut)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: _etiquetaCorta(),
                  color: color,
                  compact: true,
                ),
              ],
            ),
            if (_muestraSueldo) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  borderRadius: AppRadii.smAll,
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.payments_outlined, size: 18, color: p.accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _textoSueldo(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${registro.usuarioNombre ?? 'Sistema'} · '
              '${_fechaHora(registro.creadoEn)}',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ],
        ),
      ),
    );
  }

  bool get _muestraSueldo =>
      registro.sueldoAnterior != null || registro.sueldoNuevo != null;

  String _textoSueldo() {
    if (registro.accion == TipoAccionEmpleado.sueldoActualizado) {
      final anterior = registro.sueldoAnterior == null
          ? 'Sin sueldo'
          : formatearPrecio(registro.sueldoAnterior!);
      final nuevo = registro.sueldoNuevo == null
          ? 'Sin sueldo'
          : formatearPrecio(registro.sueldoNuevo!);
      return '$anterior → $nuevo';
    }

    if (registro.accion == TipoAccionEmpleado.eliminado &&
        registro.sueldoAnterior != null) {
      return 'Último sueldo: ${formatearPrecio(registro.sueldoAnterior!)}';
    }

    if (registro.sueldoNuevo != null) {
      return 'Sueldo: ${formatearPrecio(registro.sueldoNuevo!)}';
    }

    return 'Sin sueldo declarado';
  }

  String _etiquetaCorta() {
    return switch (registro.accion) {
      TipoAccionEmpleado.creado => 'ALTA',
      TipoAccionEmpleado.sueldoActualizado => 'SUELDO',
      TipoAccionEmpleado.eliminado => 'BAJA',
      TipoAccionEmpleado.desconocida => 'ACCIÓN',
    };
  }

  Color _color(BuildContext context) {
    return switch (registro.accion) {
      TipoAccionEmpleado.creado => context.palette.primary,
      TipoAccionEmpleado.sueldoActualizado => context.palette.accent,
      TipoAccionEmpleado.eliminado => context.palette.danger,
      TipoAccionEmpleado.desconocida => context.palette.inkMuted,
    };
  }

  IconData _icono() {
    return switch (registro.accion) {
      TipoAccionEmpleado.creado => Icons.person_add_alt_1_rounded,
      TipoAccionEmpleado.sueldoActualizado => Icons.payments_outlined,
      TipoAccionEmpleado.eliminado => Icons.person_remove_alt_1_rounded,
      TipoAccionEmpleado.desconocida => Icons.history_rounded,
    };
  }

  String _fechaHora(DateTime? fecha) {
    if (fecha == null) return '';
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year} $hora:$minuto';
  }
}
