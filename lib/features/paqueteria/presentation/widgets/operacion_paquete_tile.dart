import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/paquete.dart';

/// Fila compacta de un paquete ya retirado para la vista de operaciones/historial.
///
/// Sigue el patrón visual de [OperacionPublicacionTile] de Marketplace:
/// no renderiza la imagen en la lista y muestra el detalle completo al tocar.
class OperacionPaqueteTile extends StatelessWidget {
  const OperacionPaqueteTile({
    super.key,
    required this.paquete,
    required this.onAbrir,
  });

  final Paquete paquete;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titulo = _construirTitulo();
    final fechaRetiro = _formatearFechaTexto(
      paquete.fechaRetiro ?? paquete.fechaRecepcion,
    );
    final unidadResidente = _construirUnidadResidente();
    final retiradoPor =
        (paquete.retiradoPorNombre != null &&
            paquete.retiradoPorNombre!.trim().isNotEmpty)
        ? paquete.retiradoPorNombre!.trim()
        : 'No registrado';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onAbrir,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      titulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const _EstadoRetiradoBadge(),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final datos = [
                    _DatoOperacionPaquete(
                      icono: Icons.event_outlined,
                      etiqueta: 'Fecha de retiro',
                      valor: fechaRetiro,
                    ),
                    _DatoOperacionPaquete(
                      icono: Icons.door_front_door_outlined,
                      etiqueta: 'Unidad',
                      valor: unidadResidente,
                    ),
                    _DatoOperacionPaquete(
                      icono: Icons.person_outline,
                      etiqueta: 'Retirado por',
                      valor: retiradoPor,
                      destacado: true,
                    ),
                  ];

                  if (constraints.maxWidth < 620) {
                    return Wrap(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xs,
                      children: datos,
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < datos.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.lg),
                        Expanded(child: datos[i]),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _construirTitulo() {
    final remitente = paquete.remitente?.trim();
    if (remitente == null || remitente.isEmpty) {
      return paquete.descripcion;
    }
    return '${paquete.descripcion} · $remitente';
  }

  String _construirUnidadResidente() {
    final unidad =
        (paquete.unidadIdentificador != null &&
            paquete.unidadIdentificador!.trim().isNotEmpty)
        ? paquete.unidadIdentificador!.trim()
        : 'Sin unidad';
    final residente = paquete.residenteNombre?.trim();
    if (residente == null || residente.isEmpty) {
      return unidad;
    }
    return '$unidad · $residente';
  }

  String _formatearFechaTexto(String valor) {
    final limpio = valor.trim();
    if (limpio.isEmpty) return 'Sin fecha';
    final parsed = DateTime.tryParse(limpio);
    if (parsed == null) return limpio;
    final fecha = formatearFecha(parsed);
    if (parsed.hour == 0 && parsed.minute == 0) return fecha;
    final h = parsed.hour.toString().padLeft(2, '0');
    final m = parsed.minute.toString().padLeft(2, '0');
    return '$fecha · $h:$m';
  }
}

class _DatoOperacionPaquete extends StatelessWidget {
  const _DatoOperacionPaquete({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$etiqueta: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextSpan(
                  text: valor,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: destacado ? FontWeight.bold : FontWeight.w500,
                    color: destacado ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EstadoRetiradoBadge extends StatelessWidget {
  const _EstadoRetiradoBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Retirado',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
