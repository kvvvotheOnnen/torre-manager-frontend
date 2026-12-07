import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../domain/entities/modulo_dashboard.dart';
import '../bloc/modulos_dashboard_bloc.dart';

/// Construye la navegación lateral que comparten todas las pantallas del
/// administrador: panel, módulos del proyecto, módulos generales y el acceso
/// separado a la gestión de reservas.
List<AppNavSection> construirSeccionesAdmin({
  required List<ModuloDashboard> modulos,
  required String location,
  required ValueChanged<ModuloDashboard> onModulo,
  required VoidCallback onPanel,
  required VoidCallback onGestionReservas,
  List<AppNavSection> extras = const [],
}) {
  final secciones = <AppNavSection>[
    AppNavSection(
      title: 'Navegación',
      items: [
        AppNavItem(
          label: 'Panel',
          icon: Icons.space_dashboard_outlined,
          selected: _activo(location, AppRoutes.dashboard),
          onTap: onPanel,
        ),
      ],
    ),
  ];

  final modulosProyecto = modulos.where((modulo) => !modulo.esGeneral);
  final modulosGenerales = modulos.where((modulo) => modulo.esGeneral);

  if (modulosProyecto.isNotEmpty) {
    secciones.add(
      AppNavSection(
        title: 'Módulos del proyecto',
        items: modulosProyecto
            .map((modulo) => _itemModulo(modulo, location, onModulo))
            .toList(),
      ),
    );
  }

  final itemsGenerales = <AppNavItem>[];
  var gestionReservasAgregada = false;

  for (final modulo in modulosGenerales) {
    itemsGenerales.add(_itemModulo(modulo, location, onModulo));

    if (modulo.id == 'instalaciones_extra') {
      itemsGenerales.add(_itemGestionReservas(location, onGestionReservas));
      gestionReservasAgregada = true;
    }
  }

  if (!gestionReservasAgregada) {
    itemsGenerales.add(_itemGestionReservas(location, onGestionReservas));
  }

  if (itemsGenerales.isNotEmpty) {
    secciones.add(
      AppNavSection(title: 'Módulos generales', items: itemsGenerales),
    );
  }

  secciones.addAll(extras);
  return secciones;
}

/// Atajo para pantallas: toma los módulos del bloc global y resuelve las
/// acciones de navegación. Si la pantalla se monta sin el bloc (por ejemplo en
/// una prueba aislada), conserva el panel y el acceso a reservas.
List<AppNavSection> seccionesAdmin(
  BuildContext context, {
  required String location,
  List<AppNavSection> extras = const [],
}) {
  return construirSeccionesAdmin(
    modulos: _modulosAdmin(context),
    location: location,
    onModulo: (modulo) => abrirModuloAdmin(context, modulo),
    onPanel: () => context.go(AppRoutes.dashboard),
    onGestionReservas: () => context.go(AppRoutes.reservas),
    extras: extras,
  );
}

List<ModuloDashboard> _modulosAdmin(BuildContext context) {
  try {
    return context.watch<ModulosDashboardBloc>().state.modulos;
  } catch (_) {
    return const [];
  }
}

AppNavItem _itemModulo(
  ModuloDashboard modulo,
  String location,
  ValueChanged<ModuloDashboard> onModulo,
) {
  return AppNavItem(
    label: modulo.nombre,
    icon: iconoAdminModulo(modulo.id),
    enabled: modulo.habilitado,
    selected: _activo(location, rutaAdminModulo(modulo)),
    onTap: () => onModulo(modulo),
  );
}

AppNavItem _itemGestionReservas(
  String location,
  VoidCallback onGestionReservas,
) {
  return AppNavItem(
    label: 'Gestión de reservas',
    icon: Icons.event_note_outlined,
    selected: _activo(location, AppRoutes.reservas),
    onTap: onGestionReservas,
  );
}

bool _activo(String location, String ruta) {
  if (ruta == AppRoutes.dashboard) return location == ruta;
  return location == ruta || location.startsWith('$ruta/');
}

/// Ruta que abre cada módulo desde la barra administrativa.
String rutaAdminModulo(ModuloDashboard modulo) {
  return switch (modulo.id) {
    'solicitudes_residente' => AppRoutes.solicitudesResidente,
    'paqueteria' => AppRoutes.paqueteriaGestion,
    'alertas_noticias' => AppRoutes.alertasNoticias,
    'instalaciones_extra' => AppRoutes.adminModulo('instalaciones_extra'),
    'gastos_comunes' => AppRoutes.gastosComunes,
    'control_acceso' => AppRoutes.controlAcceso,
    'registro_conserjes' => AppRoutes.registroConserjes,
    'cambio_unidad_residente' => AppRoutes.cambioUnidadResidente,
    'registro_empleados' => AppRoutes.registroEmpleados,
    'votaciones' => AppRoutes.votaciones,
    'asistente_ia_admin' => AppRoutes.adminAsistente,
    _ => AppRoutes.adminModulo(modulo.id),
  };
}

IconData iconoAdminModulo(String id) {
  return switch (id) {
    'paqueteria' => Icons.inventory_2_outlined,
    'instalaciones_extra' => Icons.event_available_outlined,
    'gastos_comunes' => Icons.receipt_long,
    'control_acceso' => Icons.security,
    'registro_conserjes' => Icons.badge_outlined,
    'cambio_unidad_residente' => Icons.swap_horiz,
    'solicitudes_residente' => Icons.how_to_reg_outlined,
    'registro_empleados' => Icons.cleaning_services_outlined,
    'alertas_noticias' => Icons.campaign_outlined,
    'asistente_ia_admin' => Icons.cloud_upload_outlined,
    'servicios_recomendados' => Icons.handyman_outlined,
    'marketplace' => Icons.storefront_outlined,
    'votaciones' => Icons.how_to_vote_outlined,
    _ => Icons.widgets_outlined,
  };
}

void abrirModuloAdmin(BuildContext context, ModuloDashboard modulo) {
  if (!modulo.habilitado) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Este módulo no está habilitado para el proyecto.'),
        ),
      );
    return;
  }

  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.isDrawerOpen ?? false) {
    scaffold!.closeDrawer();
  }

  final ruta = rutaAdminModulo(modulo);
  if (GoRouterState.of(context).matchedLocation == ruta) return;
  context.push(ruta);
}
