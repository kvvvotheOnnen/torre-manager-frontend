import 'package:flutter/material.dart';

import '../../domain/entities/estacionamiento.dart';

class EstacionamientoCard extends StatelessWidget {
  const EstacionamientoCard({super.key, required this.estacionamiento});

  final Estacionamiento estacionamiento;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = estacionamiento.vencido
        ? Colors.orange
        : estacionamiento.ocupado
        ? Colors.red
        : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Icon(
                Icons.local_parking_rounded,
                color: color.shade700,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        estacionamiento.identificador,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        estacionamiento.esVisita ? 'Visita' : 'Unidad',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    estacionamiento.ocupado
                        ? 'Ocupado${estacionamiento.patente != null ? ' · ${estacionamiento.patente}' : ''}'
                        : 'Disponible',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (estacionamiento.vigenciaHasta != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Vigencia hasta ${_hora(estacionamiento.vigenciaHasta!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: estacionamiento.vencido
                            ? Colors.orange
                            : colors.onSurfaceVariant,
                        fontWeight: estacionamiento.vencido
                            ? FontWeight.w600
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              estacionamiento.vencido
                  ? 'Vencido'
                  : estacionamiento.ocupado
                  ? 'Ocupado'
                  : 'Libre',
              style: TextStyle(
                color: color.shade700,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hora(DateTime fecha) {
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }
}
