import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/funcion_dashboard.dart';
import 'admin_secciones.dart';
import 'icono_funcion.dart';

/// Shell compartido por las pantallas de funciones.
///
/// Mantiene la barra lateral y la barra superior consistentes con el panel,
/// sin duplicar la construcción de secciones en cada módulo.
class ShellFunciones extends StatelessWidget {
  const ShellFunciones({
    super.key,
    required this.usuario,
    required this.funciones,
    required this.location,
    required this.titulo,
    required this.body,
    this.floatingActionButton,
    this.extras = const <AppNavSection>[],
  });

  final Usuario usuario;
  final List<FuncionDashboard> funciones;
  final String location;
  final String titulo;
  final Widget body;
  final Widget? floatingActionButton;
  final List<AppNavSection> extras;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;
        final contenido = floatingActionButton == null
            ? body
            : Stack(
                children: [
                  Positioned.fill(child: body),
                  Positioned(
                    right: 24,
                    bottom: 24,
                    child: SafeArea(child: floatingActionButton!),
                  ),
                ],
              );

        return AppShell(
          sections: _construirSecciones(context),
          userName: usuario.nombre,
          roleLabel: usuario.rol.name,
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: titulo,
            avatarName: usuario.nombre,
            roleLabel: usuario.rol.name,
            compact: !esEscritorio,
            showThemeToggle: !esEscritorio,
            leading: IconButton(
              tooltip: 'Volver al panel',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go(AppRoutes.dashboard),
            ),
            onLogout: esEscritorio
                ? null
                : () => context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          body: contenido,
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones(BuildContext context) {
    if (usuario.rol == Rol.administrador) {
      return seccionesAdmin(context, location: location, extras: extras);
    }

    return [
      AppNavSection(
        title: 'Navegación',
        items: [
          AppNavItem(
            label: 'Panel',
            icon: Icons.space_dashboard_outlined,
            onTap: () => context.go(AppRoutes.dashboard),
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
                  selected: _estaSeleccionada(funcion),
                  onTap: () => abrirFuncionDashboard(context, funcion),
                ),
              )
              .toList(),
        ),
      ...extras,
    ];
  }

  bool _estaSeleccionada(FuncionDashboard funcion) {
    if (location == funcion.ruta) return true;

    return funcion.ruta == AppRoutes.paqueteria &&
        (location == AppRoutes.paqueteriaGestion ||
            location.startsWith('${AppRoutes.paqueteria}/'));
  }
}
