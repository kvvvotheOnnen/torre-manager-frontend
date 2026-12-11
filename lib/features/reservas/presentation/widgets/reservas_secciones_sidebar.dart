import 'package:flutter/material.dart';

import '../../../../core/widgets/app_shell.dart';

/// Secciones administrativas de instalaciones extra.
enum SeccionInstalacionesExtra {
  solicitudes('Solicitudes', Icons.pending_actions_outlined),
  historial('Historial', Icons.history_rounded),
  precios('Precios', Icons.price_change_outlined),
  bloqueos('Bloqueos', Icons.event_busy_outlined),
  historialBloqueos('Historial de bloqueos', Icons.fact_check_outlined),
  reportesPdf('Reportes PDF', Icons.picture_as_pdf_outlined);

  const SeccionInstalacionesExtra(this.titulo, this.icono);

  final String titulo;
  final IconData icono;
}

List<AppNavSection> construirSeccionesInstalacionesExtra({
  required SeccionInstalacionesExtra? activa,
  required bool puedeGestionar,
  required bool puedeConfigurarPrecio,
  required bool puedeBloquearDias,
  bool puedeVerReportesPdf = false,
  required ValueChanged<SeccionInstalacionesExtra> onSeleccionar,
}) {
  if (!puedeGestionar) return const [];

  final items = <AppNavItem>[
    _item(SeccionInstalacionesExtra.solicitudes, activa, onSeleccionar),
    _item(SeccionInstalacionesExtra.historial, activa, onSeleccionar),
    if (puedeConfigurarPrecio)
      _item(SeccionInstalacionesExtra.precios, activa, onSeleccionar),
    if (puedeBloquearDias) ...[
      _item(SeccionInstalacionesExtra.bloqueos, activa, onSeleccionar),
      _item(
        SeccionInstalacionesExtra.historialBloqueos,
        activa,
        onSeleccionar,
      ),
    ],
    if (puedeVerReportesPdf)
      _item(SeccionInstalacionesExtra.reportesPdf, activa, onSeleccionar),
  ];

  return [
    AppNavSection(
      title: 'Instalaciones extra',
      subtitle: 'Administración de reservas',
      items: items,
    ),
  ];
}

AppNavItem _item(
  SeccionInstalacionesExtra seccion,
  SeccionInstalacionesExtra? activa,
  ValueChanged<SeccionInstalacionesExtra> onSeleccionar,
) {
  return AppNavItem(
    label: seccion.titulo,
    icon: seccion.icono,
    selected: activa == seccion,
    onTap: () => onSeleccionar(seccion),
  );
}
