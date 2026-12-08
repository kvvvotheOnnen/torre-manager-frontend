import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../bloc/metricas_dashboard_bloc.dart';
import '../bloc/modulos_dashboard_bloc.dart';
import '../widgets/admin_secciones.dart';
import '../widgets/metricas_operativas_dashboard_view.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final proyectoId = context.read<TenantBloc>().state.proyectoActivoId;
      if (proyectoId != null) {
        context.read<ModulosDashboardBloc>().add(
          const ModulosDashboardSolicitados(),
        );
        context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardSolicitadas(),
        );
      }
    });
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TenantBloc, TenantState>(
      listenWhen: (previous, current) =>
          previous.proyectoActivoId != current.proyectoActivoId &&
          current.proyectoActivoId != null,
      listener: (context, state) {
        context.read<ModulosDashboardBloc>().add(
          const ModulosDashboardSolicitados(),
        );
        context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        );
      },
      child: BlocBuilder<TenantBloc, TenantState>(
        builder: (context, tenantState) {
          if (tenantState.status == TenantStatus.inicial ||
              tenantState.status == TenantStatus.cargando) {
            return const _EstadoDashboardCargando();
          }

          final proyecto = tenantState.proyectoActivo;
          if (proyecto == null) {
            return _EstadoDashboard(
              child: AppEmptyState(
                icon: Icons.domain_disabled_rounded,
                title: 'Sin proyectos asignados',
                message:
                    tenantState.mensaje ??
                    'No tienes proyectos asignados para administrar.',
                actionLabel: 'Reintentar',
                onAction: () => context.read<TenantBloc>().add(
                  const TenantResuelto(forzar: true),
                ),
              ),
            );
          }

          final modulosState = context.watch<ModulosDashboardBloc>().state;
          final location = GoRouterState.of(context).matchedLocation;

          return LayoutBuilder(
            builder: (context, constraints) {
              final esEscritorio = constraints.maxWidth >= 900;
              final secciones = seccionesAdmin(context, location: location);

              return AppShell(
                sections: secciones,
                userName: widget.usuario.nombre,
                roleLabel: widget.usuario.rol.name,
                onLogout: () =>
                    context.read<AuthBloc>().add(const LogoutRequested()),
                topBar: AppTopBar(
                  greeting: 'Bienvenido, ${widget.usuario.nombre}',
                  avatarName: widget.usuario.nombre,
                  roleLabel: widget.usuario.rol.name,
                  compact: !esEscritorio,
                  showThemeToggle: !esEscritorio,
                  onLogout: esEscritorio
                      ? null
                      : () => context.read<AuthBloc>().add(
                          const LogoutRequested(),
                        ),
                  notificationsCount: context
                      .watch<NotificacionesBloc>()
                      .state
                      .noLeidas,
                  onNotifications: _notificaciones,
                  selector: AppProjectSelector(
                    projects: tenantState.proyectos
                        .map(
                          (proyecto) => ProjectOption(
                            id: proyecto.id,
                            nombre: proyecto.nombre,
                          ),
                        )
                        .toList(),
                    value: tenantState.proyectoActivoId,
                    onChanged: (id) => context.read<TenantBloc>().add(
                      TenantProyectoSeleccionado(id),
                    ),
                  ),
                ),
                body: _ContenidoDashboard(
                  usuario: widget.usuario,
                  proyectoNombre: proyecto.nombre,
                  modulosState: modulosState,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EstadoDashboardCargando extends StatelessWidget {
  const _EstadoDashboardCargando();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: p.accent),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Preparando tu panel…',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: p.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoDashboard extends StatelessWidget {
  const _EstadoDashboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppBackground(child: SafeArea(child: child));
  }
}

class _ContenidoDashboard extends StatelessWidget {
  const _ContenidoDashboard({
    required this.usuario,
    required this.proyectoNombre,
    required this.modulosState,
  });

  final Usuario usuario;
  final String proyectoNombre;
  final ModulosDashboardState modulosState;

  @override
  Widget build(BuildContext context) {
    if (modulosState.status == ModulosDashboardStatus.cargando &&
        modulosState.modulos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (modulosState.status == ModulosDashboardStatus.error &&
        modulosState.modulos.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos cargar tus módulos',
        message:
            modulosState.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<ModulosDashboardBloc>().add(
          const ModulosDashboardSolicitados(),
        ),
      );
    }

    final modulos = modulosState.modulos;
    final habilitados = modulos.where((m) => m.habilitado).length;

    return AppContent(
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
            _HeroPanel(
              usuario: usuario,
              proyectoNombre: proyectoNombre,
              totalModulos: modulos.length,
              habilitados: habilitados,
            ),
            const SizedBox(height: AppSpacing.xl),
            const MetricasOperativasDashboardView(),
          ],
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.usuario,
    required this.proyectoNombre,
    required this.totalModulos,
    required this.habilitados,
  });

  final Usuario usuario;
  final String proyectoNombre;
  final int totalModulos;
  final int habilitados;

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
            right: -30,
            top: -40,
            child: Icon(
              Icons.apartment_rounded,
              size: 220,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: 'PROYECTO ACTIVO',
                color: p.accent,
                icon: Icons.place_rounded,
                compact: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Panel de $proyectoNombre',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Hola, ${usuario.nombre}. Este es el resumen operativo de tu comunidad.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _HeroStat(
                    icon: Icons.grid_view_rounded,
                    value: '$totalModulos',
                    label: 'módulos',
                  ),
                  _HeroStat(
                    icon: Icons.check_circle_outline_rounded,
                    value: '$habilitados',
                    label: 'habilitados',
                  ),
                  _HeroStat(
                    icon: Icons.lock_outline_rounded,
                    value: '${totalModulos - habilitados}',
                    label: 'bloqueados',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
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
          Icon(icon, size: 16, color: p.accent),
          const SizedBox(width: AppSpacing.sm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Colors.white.withValues(alpha: 0.72)),
          ),
        ],
      ),
    );
  }
}
