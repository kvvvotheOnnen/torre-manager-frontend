import 'package:flutter/material.dart';

/// Aviso previo al retiro de un paquete: recuerda al conserje o administrador
/// que debe pedir el carnet de residente antes de entregarlo.
///
/// Devuelve `true` solo si se pulsa "Entendido".
class AvisoCarnetRetiroDialog extends StatelessWidget {
  const AvisoCarnetRetiroDialog({super.key});

  static const mensaje =
      'Pídele a la persona que muestre su carnet de residente';

  /// Muestra el aviso y devuelve `true` si el usuario lo confirmó.
  static Future<bool> mostrar(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AvisoCarnetRetiroDialog(),
    );
    return confirmado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.badge_outlined),
      title: const Text('Verifica la identidad'),
      content: const Text(mensaje, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Entendido'),
        ),
      ],
    );
  }
}
