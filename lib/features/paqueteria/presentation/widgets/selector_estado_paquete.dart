import 'package:flutter/material.dart';

enum EstadoPaqueteVista { pendientes, retirados }

class SelectorEstadoPaquete extends StatelessWidget {
  const SelectorEstadoPaquete({
    super.key,
    required this.seleccionado,
    required this.pendientes,
    required this.onSeleccionado,
  });

  final EstadoPaqueteVista seleccionado;
  final int pendientes;
  final ValueChanged<EstadoPaqueteVista> onSeleccionado;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _BotonEstado(
          icono: Icons.hourglass_top_rounded,
          etiqueta: 'Pendientes',
          contador: pendientes,
          activo: seleccionado == EstadoPaqueteVista.pendientes,
          onPressed: () => onSeleccionado(EstadoPaqueteVista.pendientes),
        ),
        _BotonEstado(
          icono: Icons.check_circle_outline_rounded,
          etiqueta: 'Retirados',
          activo: seleccionado == EstadoPaqueteVista.retirados,
          onPressed: () => onSeleccionado(EstadoPaqueteVista.retirados),
        ),
      ],
    );
  }
}

class _BotonEstado extends StatelessWidget {
  const _BotonEstado({
    required this.icono,
    required this.etiqueta,
    this.contador,
    required this.activo,
    required this.onPressed,
  });

  final IconData icono;
  final String etiqueta;
  final int? contador;
  final bool activo;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cantidad = contador;
    final iconoWidget = cantidad != null && cantidad > 0
        ? Badge.count(count: cantidad, child: Icon(icono, size: 18))
        : Icon(icono, size: 18);

    if (activo) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: iconoWidget,
        label: Text(etiqueta),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: iconoWidget,
      label: Text(etiqueta),
    );
  }
}
