import 'package:flutter/material.dart';

import '../../domain/entities/estado_visita.dart';
import '../../domain/entities/visita.dart';

class VisitaCard extends StatelessWidget {
  const VisitaCard({
    super.key,
    required this.visita,
    this.onCancelar,
  });

  final Visita visita;
  final VoidCallback? onCancelar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visita.nombreVisitante,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${visita.unidadIdentificador} · ${visita.cantidadPersonas} ${visita.cantidadPersonas == 1 ? 'persona' : 'personas'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _EstadoChip(estado: visita.estado),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Dato(
                  icon: Icons.event_outlined,
                  texto:
                      '${visita.fecha.day}/${visita.fecha.month}/${visita.fecha.year}',
                ),
                _Dato(
                  icon: Icons.schedule_outlined,
                  texto: visita.rangoHorario,
                ),
                if (visita.requiereEstacionamiento)
                  const _Dato(
                    icon: Icons.local_parking_outlined,
                    texto: 'Requiere estacionamiento',
                  ),
                if (visita.patente != null)
                  _Dato(
                    icon: Icons.directions_car_outlined,
                    texto: visita.patente!,
                  ),
              ],
            ),
            if (visita.notas != null && visita.notas!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(visita.notas!, style: theme.textTheme.bodySmall),
            ],
            if (onCancelar != null && visita.puedeCancelar) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onCancelar,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Cancelar visita'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EstadoChip extends StatelessWidget {
  const _EstadoChip({required this.estado});

  final EstadoVisita estado;

  @override
  Widget build(BuildContext context) {
    final colores = switch (estado) {
      EstadoVisita.autorizada => Colors.blue,
      EstadoVisita.enCurso => Colors.green,
      EstadoVisita.finalizada => Colors.grey,
      EstadoVisita.cancelada => Colors.red,
      EstadoVisita.vencida => Colors.orange,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colores.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colores.withValues(alpha: 0.3)),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: colores.shade700,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.icon, required this.texto});

  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          texto,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
