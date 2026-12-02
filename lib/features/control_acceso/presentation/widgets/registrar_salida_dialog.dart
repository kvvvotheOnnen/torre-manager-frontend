import 'package:flutter/material.dart';

import '../../domain/entities/acceso.dart';

class RegistrarSalidaDialog {
  const RegistrarSalidaDialog._();

  static Future<bool?> mostrar(
    BuildContext context, {
    required Acceso acceso,
  }) {
    var cerrarVehiculo = acceso.vehiculo?.estaDentro ?? false;

    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Registrar salida'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                acceso.nombre,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${acceso.tipoPersonaEtiqueta}${acceso.unidadIdentificador != null ? ' · ${acceso.unidadIdentificador}' : ''}',
              ),
              if (acceso.vehiculo != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Vehículo ${acceso.vehiculo!.patente}'
                  '${acceso.vehiculo!.estacionamientoIdentificador != null ? ' · ${acceso.vehiculo!.estacionamientoIdentificador}' : ''}',
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cerrar también el vehículo'),
                  value: cerrarVehiculo,
                  onChanged: (valor) =>
                      setState(() => cerrarVehiculo = valor),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(cerrarVehiculo),
              child: const Text('Confirmar salida'),
            ),
          ],
        ),
      ),
    );
  }
}
