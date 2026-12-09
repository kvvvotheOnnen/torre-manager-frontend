import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../dashboard/presentation/widgets/admin_secciones.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../widgets/configuracion_gasto_comun_view.dart';
import '../widgets/historial_gasto_comun_view.dart';
import '../widgets/historial_multas_gasto_comun_view.dart';
import '../widgets/metricas_gasto_comun_view.dart';
import '../widgets/multas_gasto_comun_view.dart';
import '../widgets/visor_pagos_gasto_comun_view.dart';

enum _SeccionGastosComunes {
  metricas('Métricas', Icons.insights_outlined),
  configuracion('Configuración del gasto común', Icons.tune_rounded),
  multas('Multas', Icons.gavel_rounded),
  historialMultas('Historial de multas', Icons.history_rounded),
  historial('Historial de cambios', Icons.history_rounded),
  visorPagos('Visor de pagos', Icons.receipt_long_outlined);

  const _SeccionGastosComunes(this.titulo, this.icono);

  final String titulo;
  final IconData icono;
}

class GastosComunesScreen extends StatefulWidget {
  const GastosComunesScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<GastosComunesScreen> createState() => _GastosComunesScreenState();
}

class _GastosComunesScreenState extends State<GastosComunesScreen> {
  _SeccionGastosComunes _seccion = _SeccionGastosComunes.metricas;

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  @override
  Widget build(BuildContext context) {
    final sections = seccionesAdmin(
      context,
      location: GoRouterState.of(context).matchedLocation,
      extras: _construirSecciones(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;
        return AppShell(
          sections: sections,
          userName: widget.usuario.nombre,
          roleLabel: widget.usuario.rol.name,
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: 'Gastos comunes',
            avatarName: widget.usuario.nombre,
            roleLabel: widget.usuario.rol.name,
            compact: !esEscritorio,
            showThemeToggle: !esEscritorio,
            leading: IconButton(
              tooltip: 'Volver al panel',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go(AppRoutes.dashboard),
            ),
            notificationsCount: context
                .watch<NotificacionesBloc>()
                .state
                .noLeidas,
            onNotifications: _notificaciones,
            onLogout: esEscritorio
                ? null
                : () => context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          body: _ContenidoGastosComunes(seccion: _seccion),
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones() {
    return [
      AppNavSection(
        title: 'Gastos comunes',
        subtitle: 'Administración del gasto común',
        items: _SeccionGastosComunes.values
            .map(
              (seccion) => AppNavItem(
                label: seccion.titulo,
                icon: seccion.icono,
                selected: _seccion == seccion,
                onTap: () => setState(() => _seccion = seccion),
              ),
            )
            .toList(),
      ),
    ];
  }
}

class _ContenidoGastosComunes extends StatelessWidget {
  const _ContenidoGastosComunes({required this.seccion});

  final _SeccionGastosComunes seccion;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: AppScrollView(
        children: [
          SectionHeader(
            title: seccion.titulo,
            subtitle: 'Módulo de gasto común del condominio',
            trailing: StatusPill(
              label: 'ADMINISTRACIÓN',
              color: context.palette.accent,
              compact: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          switch (seccion) {
            _SeccionGastosComunes.metricas => const MetricasGastoComunView(),
            _SeccionGastosComunes.configuracion =>
              const ConfiguracionGastoComunView(),
            _SeccionGastosComunes.multas => const MultasGastoComunView(),
            _SeccionGastosComunes.historialMultas =>
              const HistorialMultasGastoComunView(),
            _SeccionGastosComunes.historial => const HistorialGastoComunView(),
            _SeccionGastosComunes.visorPagos =>
              const VisorPagosGastoComunView(),
          },
        ],
      ),
    );
  }
}
