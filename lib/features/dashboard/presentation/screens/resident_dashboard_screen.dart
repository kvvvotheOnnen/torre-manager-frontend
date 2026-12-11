import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../bloc/funciones_dashboard_bloc.dart';
import '../bloc/resumen_residente_bloc.dart';
import '../widgets/icono_funcion.dart';
import '../widgets/resumen_residente_dashboard_view.dart';
import '../widgets/refrescar_al_volver_al_panel.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';

/// Dashboard del residente/propietario.
///
/// Las tarjetas se componen exclusivamente desde `GET /api/dashboard/funciones`.
/// El backend ya filtró por capacidad y por módulo habilitado del proyecto; el
/// cliente no mantiene listas de módulos por rol.
class ResidentDashboardScreen extends StatefulWidget {
  const ResidentDashboardScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<ResidentDashboardScreen> createState() =>
      _ResidentDashboardScreenState();
}

class _ResidentDashboardScreenState extends State<ResidentDashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    context.read<ResumenResidenteBloc>().add(
      const ResumenResidenteSolicitado(),
    );
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  /// El panel queda montado bajo los módulos abiertos con `push`: al volver
  /// se recargan los datos en segundo plano para reflejar lo que cambió.
  void _alVolverAlPanel() {
    context.read<ResumenResidenteBloc>().add(
      const ResumenResidenteSolicitado(),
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
    final rolLabel = (tenant.rolActivo ?? widget.usuario.rol).name;

    final sections = [
      AppNavSection(
        title: 'Módulos',
        subtitle: 'Todo lo que necesitas de tu comunidad',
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
        context.read<ResumenResidenteBloc>().add(
          const ResumenResidenteRefrescado(),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final esEscritorio = constraints.maxWidth >= 900;
          return AppShell(
            sections: sections,
            userName: widget.usuario.nombre,
            roleLabel: rolLabel,
            onLogout: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
            topBar: AppTopBar(
              greeting: 'Bienvenido, ${widget.usuario.nombre}',
              avatarName: widget.usuario.nombre,
              roleLabel: rolLabel,
              compact: !esEscritorio,
              showThemeToggle: !esEscritorio,
              selector: tenant.proyectos.length > 1
                  ? AppProjectSelector(
                      projects: tenant.proyectos
                          .map(
                            (proyecto) => ProjectOption(
                              id: proyecto.id,
                              nombre: proyecto.nombre,
                              detalle: proyecto.unidades
                                  .map((unidad) => unidad.etiqueta)
                                  .join(', '),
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
            body: _ContenidoResidente(usuario: widget.usuario),
          );
        },
      ),
    );
  }
}

class _ContenidoResidente extends StatelessWidget {
  const _ContenidoResidente({required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContent),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xxl + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeroResidente(usuario: usuario),
              const SizedBox(height: AppSpacing.xl),
              const ResumenResidenteDashboardView(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroResidente extends StatelessWidget {
  const _HeroResidente({required this.usuario});

  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: p.hero,
        borderRadius: AppRadii.xlAll,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: AppShadows.glow(p.primary),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -34,
            child: Icon(
              Icons.home_work_rounded,
              size: 210,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: 'RESIDENTE',
                color: p.accent,
                icon: Icons.key_rounded,
                compact: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                usuario.rol == Rol.propietario
                    ? 'Panel de propietario'
                    : 'Panel de residente',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Hola, ${usuario.nombre}. Este es el resumen de tu comunidad.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: const [
                  _HeroChip(
                    icon: Icons.inventory_2_rounded,
                    label: 'Paquetería',
                  ),
                  _HeroChip(icon: Icons.receipt_long_rounded, label: 'Gastos'),
                  _HeroChip(icon: Icons.security_rounded, label: 'Accesos'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: p.accent),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
          ),
        ],
      ),
    );
  }
}
