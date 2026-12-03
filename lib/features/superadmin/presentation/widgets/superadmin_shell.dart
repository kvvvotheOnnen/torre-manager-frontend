import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import 'superadmin_modulos.dart';

/// Shell visual compartido por las pantallas del superadmin.
///
/// Mantiene el sidebar, el top bar y la navegación entre módulos sin
/// duplicar la construcción en cada pantalla.
class SuperadminShell extends StatelessWidget {
  const SuperadminShell({
    super.key,
    required this.usuario,
    required this.selectedRoute,
    required this.body,
  });

  final Usuario usuario;
  final String selectedRoute;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;

        return AppShell(
          sections: _construirSecciones(context),
          userName: usuario.nombre,
          roleLabel: usuario.rol.name,
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: 'Bienvenido, ${usuario.nombre}',
            avatarName: usuario.nombre,
            roleLabel: usuario.rol.name,
            compact: !esEscritorio,
            showThemeToggle: !esEscritorio,
            onLogout: esEscritorio
                ? null
                : () => context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          body: body,
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones(BuildContext context) {
    return [
      AppNavSection(
        title: 'Navegación',
        items: [
          AppNavItem(
            label: 'Panel',
            icon: Icons.space_dashboard_outlined,
            onTap: () {
              HapticFeedback.selectionClick();
              context.go(AppRoutes.dashboard);
            },
          ),
        ],
      ),
      AppNavSection(
        title: 'Administración',
        subtitle: 'Gobierno de la plataforma',
        items: superadminModulos
            .map(
              (modulo) => AppNavItem(
                label: modulo.titulo,
                icon: modulo.icono,
                selected: selectedRoute == modulo.ruta,
                onTap: () {
                  if (selectedRoute == modulo.ruta) return;
                  HapticFeedback.selectionClick();
                  context.push(modulo.ruta);
                },
              ),
            )
            .toList(),
      ),
    ];
  }
}
