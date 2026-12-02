import 'package:flutter/material.dart';

import '../../domain/entities/acceso.dart';

class AccesoCard extends StatelessWidget {
  const AccesoCard({
    super.key,
    required this.acceso,
    this.onSalida,
  });

  final Acceso acceso;
  final VoidCallback? onSalida;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vehiculo = acceso.vehiculo;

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
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    acceso.esVisita
                        ? Icons.person_pin_circle_outlined
                        : Icons.home_outlined,
                    color: colors.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        acceso.nombre,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${acceso.tipoPersonaEtiqueta}${acceso.unidadIdentificador != null ? ' · ${acceso.unidadIdentificador}' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _EstadoAcceso(estaDentro: acceso.estaDentro),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _Dato(
                  icon: Icons.login_rounded,
                  texto: 'Entrada ${_hora(acceso.ocurridoAt)}',
                ),
                if (acceso.salidaEn != null)
                  _Dato(
                    icon: Icons.logout_rounded,
                    texto: 'Salida ${_hora(acceso.salidaEn!)}',
                  ),
                if (vehiculo != null)
                  _Dato(
                    icon: Icons.directions_car_outlined,
                    texto: vehiculo.patente,
                  ),
                if (vehiculo?.estacionamientoIdentificador != null)
                  _Dato(
                    icon: Icons.local_parking_outlined,
                    texto: vehiculo!.estacionamientoIdentificador!,
                  ),
              ],
            ),
            if (vehiculo != null && vehiculo.vencido) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Estacionamiento fuera de horario',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (onSalida != null && acceso.estaDentro) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onSalida,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Registrar salida'),
                ),
              ),
            ],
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

class _EstadoAcceso extends StatelessWidget {
  const _EstadoAcceso({required this.estaDentro});

  final bool estaDentro;

  @override
  Widget build(BuildContext context) {
    final color = estaDentro ? Colors.green : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        estaDentro ? 'Dentro' : 'Fuera',
        style: TextStyle(
          color: color.shade700,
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
