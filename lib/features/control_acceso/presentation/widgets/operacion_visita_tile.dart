import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/estado_visita.dart';
import '../../domain/entities/visita.dart';

/// Fila compacta de una visita pasada (finalizada, vencida o cancelada)
/// para la pestaña de operaciones/historial de Control de Acceso.
class OperacionVisitaTile extends StatelessWidget {
  const OperacionVisitaTile({
    super.key,
    required this.visita,
    required this.onAbrir,
  });

  final Visita visita;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titulo = _construirTitulo();
    final fechaHorario = '${formatearFecha(visita.fecha)} · ${visita.rangoHorario}';
    final unidadResidente = _construirUnidadResidente();
    final (etiquetaVehiculo, valorVehiculo, destacarVehiculo) =
        _construirDatoVehiculo();
    final notas = visita.notas?.trim();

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
                  _EstadoVisitaBadge(estado: visita.estado),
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
                    _DatoOperacionVisita(
                      icono: Icons.event_outlined,
                      etiqueta: 'Fecha visita',
                      valor: fechaHorario,
                    ),
                    _DatoOperacionVisita(
                      icono: Icons.door_front_door_outlined,
                      etiqueta: 'Unidad',
                      valor: unidadResidente,
                    ),
                    _DatoOperacionVisita(
                      icono: visita.patente != null
                          ? Icons.directions_car_outlined
                          : Icons.directions_walk_outlined,
                      etiqueta: etiquetaVehiculo,
                      valor: valorVehiculo,
                      destacado: destacarVehiculo,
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
              if (notas != null && notas.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Nota: $notas',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: visita.estado == EstadoVisita.cancelada
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _construirTitulo() {
    final partes = <String>[visita.nombreVisitante];
    final doc = visita.documento?.trim();
    if (doc != null && doc.isNotEmpty) {
      partes.add(doc);
    }
    if (visita.cantidadPersonas > 1) {
      partes.add('(${visita.cantidadPersonas} personas)');
    }
    return partes.join(' · ');
  }

  String _construirUnidadResidente() {
    final unidad = visita.unidadIdentificador.trim().isNotEmpty
        ? visita.unidadIdentificador.trim()
        : 'Sin unidad';
    final residente = visita.usuarioNombre?.trim();
    if (residente == null || residente.isEmpty) {
      return unidad;
    }
    return '$unidad · $residente';
  }

  (String, String, bool) _construirDatoVehiculo() {
    final patente = visita.patente?.trim();
    if (patente != null && patente.isNotEmpty) {
      return ('Patente', patente, true);
    }
    if (visita.requiereEstacionamiento) {
      return ('Vehículo', 'Con estacionamiento', false);
    }
    return ('Vehículo', 'Peatonal', false);
  }
}

class _DatoOperacionVisita extends StatelessWidget {
  const _DatoOperacionVisita({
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

class _EstadoVisitaBadge extends StatelessWidget {
  const _EstadoVisitaBadge({required this.estado});

  final EstadoVisita estado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (fondo, texto) = switch (estado) {
      EstadoVisita.finalizada => (
        theme.colorScheme.primaryContainer,
        theme.colorScheme.onPrimaryContainer,
      ),
      EstadoVisita.vencida => (
        theme.colorScheme.secondaryContainer,
        theme.colorScheme.onSecondaryContainer,
      ),
      EstadoVisita.cancelada => (
        theme.colorScheme.errorContainer,
        theme.colorScheme.onErrorContainer,
      ),
      _ => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado.etiqueta,
        style: theme.textTheme.labelSmall?.copyWith(
          color: texto,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Diálogo compacto de detalle para una visita pasada al tocar su fila.
class VisitaPasadaDetalleDialog extends StatelessWidget {
  const VisitaPasadaDetalleDialog({super.key, required this.visita});

  final Visita visita;

  static Future<void> mostrar(BuildContext context, Visita visita) {
    return showDialog<void>(
      context: context,
      builder: (_) => VisitaPasadaDetalleDialog(visita: visita),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        children: [
          Expanded(
            child: Text(
              visita.nombreVisitante,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _EstadoVisitaBadge(estado: visita.estado),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FilaDetalleVisita(
                icono: Icons.event_outlined,
                etiqueta: 'Fecha y horario',
                valor: '${formatearFecha(visita.fecha)} · ${visita.rangoHorario}',
              ),
              _FilaDetalleVisita(
                icono: Icons.door_front_door_outlined,
                etiqueta: 'Unidad',
                valor: visita.unidadIdentificador,
              ),
              if (visita.usuarioNombre != null &&
                  visita.usuarioNombre!.trim().isNotEmpty)
                _FilaDetalleVisita(
                  icono: Icons.person_outline,
                  etiqueta: 'Autorizada por',
                  valor: visita.usuarioNombre!,
                ),
              if (visita.documento != null &&
                  visita.documento!.trim().isNotEmpty)
                _FilaDetalleVisita(
                  icono: Icons.badge_outlined,
                  etiqueta: 'Documento',
                  valor: visita.documento!,
                ),
              if (visita.telefono != null &&
                  visita.telefono!.trim().isNotEmpty)
                _FilaDetalleVisita(
                  icono: Icons.phone_outlined,
                  etiqueta: 'Teléfono',
                  valor: visita.telefono!,
                ),
              _FilaDetalleVisita(
                icono: Icons.groups_outlined,
                etiqueta: 'Personas',
                valor:
                    '${visita.cantidadPersonas} ${visita.cantidadPersonas == 1 ? 'persona' : 'personas'}',
              ),
              _FilaDetalleVisita(
                icono: Icons.local_parking_outlined,
                etiqueta: 'Estacionamiento',
                valor: visita.requiereEstacionamiento ? 'Requerido' : 'No requerido',
              ),
              if (visita.patente != null && visita.patente!.trim().isNotEmpty)
                _FilaDetalleVisita(
                  icono: Icons.directions_car_outlined,
                  etiqueta: 'Patente',
                  valor: visita.patente!,
                ),
              if (visita.notas != null && visita.notas!.trim().isNotEmpty)
                _FilaDetalleVisita(
                  icono: Icons.notes_outlined,
                  etiqueta: 'Notas',
                  valor: visita.notas!,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}

class _FilaDetalleVisita extends StatelessWidget {
  const _FilaDetalleVisita({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$etiqueta: ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextSpan(
                    text: valor,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
