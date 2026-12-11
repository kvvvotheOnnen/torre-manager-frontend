import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/funciones_dashboard_bloc.dart';
import '../bloc/metricas_dashboard_bloc.dart';
import '../widgets/icono_funcion.dart';
import '../widgets/metricas_conserje_dashboard_view.dart';
import '../widgets/refrescar_al_volver_al_panel.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';

/// Dashboard del conserje.
///
/// Las tarjetas se componen exclusivamente desde `GET /api/dashboard/funciones`;
/// no hay listas de módulos hardcodeadas por rol.
class ConserjeDashboardScreen extends StatefulWidget {
  const ConserjeDashboardScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<ConserjeDashboardScreen> createState() =>
      _ConserjeDashboardScreenState();
}

class _ConserjeDashboardScreenState extends State<ConserjeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    context.read<MetricasDashboardBloc>().add(
      const MetricasDashboardSolicitadas(),
    );
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  /// El panel queda montado bajo los módulos abiertos con `push`: al volver
  /// se recargan los datos en segundo plano para reflejar lo que cambió.
  void _alVolverAlPanel() {
    context.read<MetricasDashboardBloc>().add(
      const MetricasDashboardSolicitadas(),
    );
  }

  @override
  Widget build(BuildContext context) => RefrescarAlVolverAlPanel(
    onVolver: _alVolverAlPanel,
    child: Builder(builder: _construir),
  );

  Widget _construir(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;
    final tenant = context.watch<TenantBloc>().state;

    final sections = [
      AppNavSection(
        title: 'Módulos',
        subtitle: 'Herramientas de conserjería',
        items: funciones
            .map(
              (funcion) => AppNavItem(
                label: funcion.titulo,
                icon: iconoDeFuncion(funcion.icono),
                selected: location == funcion.ruta,
                onTap: () => abrirFuncionDashboard(context, funcion),
              ),
            )
            .toList(),
      ),
    ];

    return BlocListener<TenantBloc, TenantState>(
      listenWhen: (previous, current) =>
          previous.proyectoActivoId != current.proyectoActivoId &&
          current.proyectoActivoId != null,
      listener: (context, state) {
        context.read<FuncionesDashboardBloc>().add(
          const FuncionesRefrescadas(),
        );
        context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final esEscritorio = constraints.maxWidth >= 900;
          return AppShell(
            sections: sections,
            userName: widget.usuario.nombre,
            roleLabel:
                (context.watch<TenantBloc>().state.rolActivo ??
                        widget.usuario.rol)
                    .name,
            onLogout: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
            topBar: AppTopBar(
              greeting: 'Bienvenido, ${widget.usuario.nombre}',
              avatarName: widget.usuario.nombre,
              roleLabel:
                  (context.watch<TenantBloc>().state.rolActivo ??
                          widget.usuario.rol)
                      .name,
              compact: !esEscritorio,
              showThemeToggle: !esEscritorio,
              selector: tenant.proyectos.length > 1
                  ? AppProjectSelector(
                      projects: tenant.proyectos
                          .map(
                            (proyecto) => ProjectOption(
                              id: proyecto.id,
                              nombre: proyecto.nombre,
                            ),
                          )
                          .toList(),
                      value: tenant.proyectoActivoId,
                      onChanged: (id) => context.read<TenantBloc>().add(
                        TenantProyectoSeleccionado(id),
                      ),
                    )
                  : null,
              onLogout: esEscritorio
                  ? null
                  : () => context.read<AuthBloc>().add(const LogoutRequested()),
              notificationsCount: context
                  .watch<NotificacionesBloc>()
                  .state
                  .noLeidas,
              onNotifications: _notificaciones,
            ),
            body: _ContenidoConserje(usuario: widget.usuario),
          );
        },
      ),
    );
  }
}

class _ContenidoConserje extends StatelessWidget {
  const _ContenidoConserje({required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroConserje(usuario: usuario),
            const SizedBox(height: AppSpacing.lg),
            const MetricasConserjeDashboardView(),
          ],
        ),
      ),
    );
  }
}

class _HeroConserje extends StatelessWidget {
  const _HeroConserje({required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: p.hero,
        borderRadius: AppRadii.xlAll,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: AppShadows.glow(p.primary),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -30,
            child: Icon(
              Icons.support_agent_rounded,
              size: 200,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: 'CONSERJERÍA',
                color: p.accent,
                icon: Icons.badge_rounded,
                compact: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Panel de conserje',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Hola, ${usuario.nombre}. Este es el resumen operativo del recinto.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
