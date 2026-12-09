import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../../domain/entities/funcion_dashboard.dart';
import '../bloc/funciones_dashboard_bloc.dart';
import 'admin_secciones.dart';
import 'icono_funcion.dart';

/// Construye la navegación lateral según el rol activo.
///
/// El administrador conserva el catálogo de módulos del proyecto; el resto de
/// roles navega con las funciones que el backend autorizó. Así ninguna pantalla
/// de módulo pierde el acceso al resto del panel.
List<AppNavSection> seccionesNavegacionPorRol(
  BuildContext context, {
  required Usuario usuario,
  required String location,
  List<AppNavSection> extras = const [],
  List<FuncionDashboard>? funciones,
  Rol? rolActivo,
}) {
  final rol = rolActivo ?? _rolActivo(context, usuario);

  if (rol == Rol.administrador) {
    return seccionesAdmin(context, location: location, extras: extras);
  }

  final funcionesVisibles = funciones ?? _funciones(context);

  return construirSeccionesFunciones(
    funciones: funcionesVisibles,
    location: location,
    onPanel: () => context.go(AppRoutes.dashboard),
    onAbrir: (funcion) => abrirFuncionDashboard(context, funcion),
    extras: extras,
  );
}

/// Secciones de navegación para roles que operan con funciones autorizadas.
List<AppNavSection> construirSeccionesFunciones({
  required List<FuncionDashboard> funciones,
  required String location,
  required VoidCallback onPanel,
  required ValueChanged<FuncionDashboard> onAbrir,
  List<AppNavSection> extras = const [],
}) {
  return [
    AppNavSection(
      title: 'Navegación',
      items: [
        AppNavItem(
          label: 'Panel',
          icon: Icons.space_dashboard_outlined,
          selected: location == AppRoutes.dashboard,
          onTap: onPanel,
        ),
      ],
    ),
    if (funciones.isNotEmpty)
      AppNavSection(
        title: 'Comunidad',
        subtitle: 'Funciones del recinto',
        items: funciones
            .map(
              (funcion) => AppNavItem(
                label: funcion.titulo,
                icon: iconoDeFuncion(funcion.icono),
                selected: _estaSeleccionada(location, funcion),
                onTap: () => onAbrir(funcion),
              ),
            )
            .toList(),
      ),
    ...extras,
  ];
}

Rol _rolActivo(BuildContext context, Usuario usuario) {
  try {
    return context.watch<TenantBloc>().state.rolActivo ?? usuario.rol;
  } catch (_) {
    return usuario.rol;
  }
}

List<FuncionDashboard> _funciones(BuildContext context) {
  try {
    return context.watch<FuncionesDashboardBloc>().state.funciones;
  } catch (_) {
    return const <FuncionDashboard>[];
  }
}

bool _estaSeleccionada(String location, FuncionDashboard funcion) {
  if (location == funcion.ruta) return true;

  return funcion.ruta == AppRoutes.paqueteria &&
      (location == AppRoutes.paqueteriaGestion ||
          location.startsWith('${AppRoutes.paqueteria}/'));
}
