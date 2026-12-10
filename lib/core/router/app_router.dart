import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/usuario.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/asistente/presentation/screens/asistente_admin_screen.dart';
import '../../features/asistente/presentation/screens/asistente_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/cambio_unidad_residente/presentation/screens/cambio_unidad_residente_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/modulo_proximamente_screen.dart';
import '../../features/gastos_comunes/presentation/screens/gastos_comunes_screen.dart';
import '../../features/gastos_comunes/presentation/screens/historial_pagos_gasto_comun_screen.dart';
import '../../features/gastos_comunes/presentation/screens/mis_gastos_comunes_screen.dart';
import '../../features/gastos_comunes/presentation/screens/pago_resultado_screen.dart';
import '../../features/reportes/presentation/screens/reportes_diarios_screen.dart';
import '../../features/registro_residente/presentation/screens/registro_wizard_screen.dart';
import '../../features/residente/presentation/screens/mi_informacion_screen.dart';
import '../../features/paqueteria/presentation/screens/mis_paquetes_screen.dart';
import '../../features/paqueteria/presentation/screens/paqueteria_gestion_screen.dart';
import '../../features/marketplace/presentation/screens/marketplace_screen.dart';
import '../../features/reservas/presentation/screens/reservas_screen.dart';
import '../../features/alertas_noticias/presentation/screens/alertas_noticias_screen.dart';
import '../../features/conserjes/presentation/screens/registro_conserjes_screen.dart';
import '../../features/control_acceso/presentation/screens/control_acceso_screen.dart';
import '../../features/empleados/presentation/screens/registro_empleados_screen.dart';
import '../../features/notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../features/servicios/presentation/screens/servicios_screen.dart';
import '../../features/votaciones/presentation/screens/votaciones_screen.dart';
import '../../features/infraestructura/presentation/screens/infraestructura_screen.dart';
import '../../features/superadmin/presentation/screens/administradores_screen.dart';
import '../../features/superadmin/presentation/screens/proyectos_screen.dart';
import '../../features/tenant/presentation/bloc/tenant_bloc.dart';
import '../../features/solicitar_unidad/presentation/screens/solicitar_unidad_screen.dart';
import '../../features/solicitudes_residente/presentation/screens/gestion_residentes_screen.dart';
import '../../features/solicitudes_residente/presentation/screens/solicitud_pendiente_screen.dart';
import '../../features/tenant/presentation/screens/selector_proyecto_screen.dart';
import '../widgets/app_background.dart';
import '../widgets/app_title.dart';
import '../widgets/brand_mark.dart';
import '../theme/app_colors.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String registro = '/registro';
  static const String dashboard = '/dashboard';
  static const String residenteMiInformacion = '/residente/mi-informacion';
  static const String residenteSolicitarUnidad = '/residente/solicitar-unidad';
  static const String residenteAsistente = '/residente/ia';
  static const String residenteGastos = '/residente/gastos-comunes';
  static const String residenteHistorialGastos =
      '/residente/gastos-comunes/historial';
  static const String adminAsistente = '/admin/modulos/asistente_ia_admin';
  static const String gastosComunes = '/admin/modulos/gastos_comunes';
  static const String reportes = '/admin/modulos/reportes';
  static const String solicitudesResidente =
      '/admin/modulos/solicitudes_residente';
  static const String solicitudPendiente = '/solicitud-pendiente';
  static const String notificaciones = '/notificaciones';
  static const String paqueteria = '/paqueteria';
  static const String paqueteriaGestion = '/paqueteria/gestion';
  static const String servicios = '/servicios';
  static const String marketplace = '/marketplace';
  static const String votaciones = '/votaciones';
  static const String votacionesHistorial = '/votaciones/historial';
  static const String reservas = '/reservas';
  static const String alertasNoticias = '/alertas-noticias';
  static const String selectorProyecto = '/selector-proyecto';
  static const String pagoResultado = '/pago/resultado';
  static const String superadminInfraestructura = '/superadmin/infraestructura';
  static const String adminModulos = '/admin/modulos';
  static const String cambioUnidadResidente =
      '/admin/modulos/cambio_unidad_residente';
  static const String controlAcceso = '/admin/modulos/control_acceso';
  static const String registroConserjes = '/admin/modulos/registro_conserjes';
  static const String registroEmpleados = '/admin/modulos/registro_empleados';
  static String adminModulo(String id) =>
      '$adminModulos/${Uri.encodeComponent(id)}';
  static const String superadminProyectos = '/superadmin/proyectos';
  static const String superadminAdministradores = '/superadmin/administradores';

  /// Todos los roles llegan al mismo dashboard; los módulos varían por rol.
  static String homeForRol(Rol rol) => dashboard;
}

GoRouter buildRouter(AuthBloc authBloc, TenantBloc tenantBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _AuthStateListenable(authBloc, tenantBloc),
    errorBuilder: (context, state) => AppTitle(
      title: 'Pantalla no disponible',
      child: _RutaErrorScreen(ubicacion: state.uri.toString()),
    ),
    redirect: (context, state) {
      final authState = authBloc.state;
      final tenantState = tenantBloc.state;
      final location = state.matchedLocation;

      final isSplash = location == AppRoutes.splash;
      final isLogin = location == AppRoutes.login;
      final isRegistro = location == AppRoutes.registro;
      final isSelector = location == AppRoutes.selectorProyecto;
      final isPagoResultado = location == AppRoutes.pagoResultado;
      final isAdminRoute = location.startsWith('/admin');
      final isSuperadminRoute = location.startsWith('/superadmin');
      final isResidenteRoute = location.startsWith('/residente');

      switch (authState) {
        case AuthInitial():
        case AuthLoading():
          return isSplash || isLogin || isRegistro || isPagoResultado
              ? null
              : AppRoutes.splash;
        case AuthSuccess():
          final rol = authState.usuario.rol;
          final rolActivo = rol == Rol.superadmin
              ? rol
              : (tenantState.rolActivo ?? rol);

          if (isPagoResultado) return null;

          if (isSplash || isLogin || isRegistro) {
            if (rol == Rol.superadmin) return AppRoutes.dashboard;

            switch (tenantState.status) {
              case TenantStatus.inicial:
              case TenantStatus.cargando:
                return isSplash ? null : AppRoutes.splash;
              case TenantStatus.seleccionPendiente:
                return AppRoutes.selectorProyecto;
              case TenantStatus.sinProyectos:
                if (rolActivo == Rol.residente ||
                    rolActivo == Rol.propietario) {
                  return AppRoutes.solicitudPendiente;
                }
                return AppRoutes.dashboard;
              case TenantStatus.listo:
                return AppRoutes.dashboard;
            }
          }

          final esSolicitudPendiente = location == AppRoutes.solicitudPendiente;

          if (esSolicitudPendiente &&
              rolActivo != Rol.residente &&
              rolActivo != Rol.propietario) {
            return AppRoutes.dashboard;
          }

          final esGestionResidentes =
              location == AppRoutes.solicitudesResidente;
          final esControlAcceso = location == AppRoutes.controlAcceso;
          final esGastosComunes = location == AppRoutes.gastosComunes;
          final esRegistroConserjes = location == AppRoutes.registroConserjes;
          final esRegistroEmpleados = location == AppRoutes.registroEmpleados;
          final esCambioUnidad = location == AppRoutes.cambioUnidadResidente;
          final esReportes = location == AppRoutes.reportes;
          final esVotaciones =
              location == AppRoutes.votaciones ||
              location == AppRoutes.votacionesHistorial;
          final esModuloProximamente =
              location.startsWith('/admin/modulos') &&
              !esGestionResidentes &&
              !esControlAcceso &&
              !esGastosComunes &&
              !esRegistroConserjes &&
              !esRegistroEmpleados &&
              !esCambioUnidad &&
              !esReportes;

          if (esRegistroConserjes &&
              rolActivo != Rol.administrador &&
              rolActivo != Rol.superadmin) {
            return AppRoutes.dashboard;
          }

          if (esGestionResidentes &&
              rolActivo != Rol.administrador &&
              rolActivo != Rol.conserje &&
              rolActivo != Rol.superadmin) {
            return AppRoutes.dashboard;
          }

          if (isAdminRoute &&
              !esModuloProximamente &&
              !esGestionResidentes &&
              !esControlAcceso &&
              rolActivo != Rol.administrador &&
              rolActivo != Rol.superadmin) {
            return AppRoutes.dashboard;
          }

          if (isSuperadminRoute && rolActivo != Rol.superadmin) {
            return AppRoutes.dashboard;
          }

          if (isResidenteRoute &&
              rolActivo != Rol.residente &&
              rolActivo != Rol.propietario) {
            return AppRoutes.dashboard;
          }

          if (esVotaciones && rolActivo == Rol.conserje) {
            return AppRoutes.dashboard;
          }

          // Enrutamiento multi-tenant para roles con proyecto activo.
          if (rol != Rol.superadmin) {
            if (tenantState.status == TenantStatus.inicial ||
                tenantState.status == TenantStatus.cargando) {
              return AppRoutes.splash;
            }
            if (tenantState.status == TenantStatus.seleccionPendiente) {
              return isSelector ? null : AppRoutes.selectorProyecto;
            }
            if (tenantState.status == TenantStatus.sinProyectos &&
                (rolActivo == Rol.residente || rolActivo == Rol.propietario)) {
              return esSolicitudPendiente ? null : AppRoutes.solicitudPendiente;
            }
            if (tenantState.status == TenantStatus.listo &&
                esSolicitudPendiente) {
              return AppRoutes.dashboard;
            }
            if (isSelector) return AppRoutes.dashboard;
          }

          return null;
        case AuthUnauthenticated():
        case AuthError():
          return (isLogin || isRegistro || isPagoResultado)
              ? null
              : AppRoutes.login;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.pagoResultado,
        builder: (context, state) => const AppTitle(
          title: 'Resultado del pago',
          child: PagoResultadoScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            const AppTitle(title: 'Cargando', child: _SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            const AppTitle(title: 'Ingresar', child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.registro,
        builder: (context, state) => const AppTitle(
          title: 'Registro de residente',
          child: RegistroWizardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Panel',
            child: DashboardScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.selectorProyecto,
        builder: (context, state) => const AppTitle(
          title: 'Seleccionar recinto',
          child: SelectorProyectoScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.superadminInfraestructura,
        builder: (context, state) => const AppTitle(
          title: 'Infraestructura',
          child: InfraestructuraScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminAsistente,
        builder: (context, state) => const AppTitle(
          title: 'Asistente IA',
          child: AsistenteAdminScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.solicitudesResidente,
        builder: (context, state) => const AppTitle(
          title: 'Gestión de residentes',
          child: GestionResidentesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.residenteSolicitarUnidad,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Solicitar otra unidad',
            child: SolicitarUnidadScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.solicitudPendiente,
        builder: (context, state) => const AppTitle(
          title: 'Solicitud pendiente',
          child: SolicitudPendienteScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notificaciones,
        builder: (context, state) => const AppTitle(
          title: 'Notificaciones',
          child: NotificacionesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminModulo('servicios_recomendados'),
        builder: (context, state) => const AppTitle(
          title: 'Servicios recomendados',
          child: ServiciosScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminModulo('marketplace'),
        builder: (context, state) =>
            const AppTitle(title: 'Marketplace', child: MarketplaceScreen()),
      ),
      GoRoute(
        path: AppRoutes.controlAcceso,
        builder: (context, state) {
          final vistaInicial = state.extra is String
              ? state.extra! as String
              : null;
          return AppTitle(
            title: 'Control de acceso',
            child: ControlAccesoScreen(vistaInicial: vistaInicial),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.registroConserjes,
        builder: (context, state) => const AppTitle(
          title: 'Registro de conserjes',
          child: RegistroConserjesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.registroEmpleados,
        builder: (context, state) => const AppTitle(
          title: 'Registro de otros empleados',
          child: RegistroEmpleadosScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.gastosComunes,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Gastos comunes',
            child: GastosComunesScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.reportes,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Reportes',
            child: ReportesDiariosScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.cambioUnidadResidente,
        builder: (context, state) => const AppTitle(
          title: 'Cambio de unidad de residente',
          child: CambioUnidadResidenteScreen(),
        ),
      ),
      GoRoute(
        path: '${AppRoutes.adminModulos}/:id',
        builder: (context, state) {
          final args = state.extra is ProximamenteArgs
              ? state.extra! as ProximamenteArgs
              : null;
          return AppTitle(
            title: args?.titulo ?? 'Módulo',
            child: ModuloProximamenteScreen(
              moduloId: state.pathParameters['id'] ?? '',
              titulo: args?.titulo,
              descripcion: args?.descripcion,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.residenteAsistente,
        builder: (context, state) =>
            const AppTitle(title: 'Asistente IA', child: AsistenteScreen()),
      ),
      GoRoute(
        path: AppRoutes.residenteMiInformacion,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Mi información',
            child: MiInformacionScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.residenteGastos,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Gastos comunes',
            child: MisGastosComunesScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.residenteHistorialGastos,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Historial de pagos',
            child: HistorialPagosGastoComunScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paqueteria,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Paquetería',
            child: MisPaquetesScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.paqueteriaGestion,
        builder: (context, state) {
          final usuario = state.extra is Usuario
              ? state.extra! as Usuario
              : _usuarioDesdeBloc(context);
          return AppTitle(
            title: 'Gestión de paquetería',
            child: PaqueteriaGestionScreen(usuario: usuario),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.servicios,
        builder: (context, state) => const AppTitle(
          title: 'Servicios recomendados',
          child: ServiciosScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.marketplace,
        builder: (context, state) =>
            const AppTitle(title: 'Marketplace', child: MarketplaceScreen()),
      ),
      GoRoute(
        path: AppRoutes.votaciones,
        builder: (context, state) => AppTitle(
          title: 'Votaciones',
          child: VotacionesScreen(
            usuario: _usuarioDesdeBloc(context),
            vista: VotacionesVista.activas,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.votacionesHistorial,
        builder: (context, state) => AppTitle(
          title: 'Historial de votaciones',
          child: VotacionesScreen(
            usuario: _usuarioDesdeBloc(context),
            vista: VotacionesVista.historial,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.reservas,
        builder: (context, state) => const AppTitle(
          title: 'Reserva de espacios comunes',
          child: ReservasScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.alertasNoticias,
        builder: (context, state) => const AppTitle(
          title: 'Alertas y noticias',
          child: AlertasNoticiasScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.superadminProyectos,
        builder: (context, state) => const AppTitle(
          title: 'Gestión de proyectos',
          child: ProyectosScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.superadminAdministradores,
        builder: (context, state) => const AppTitle(
          title: 'Administradores',
          child: AdministradoresScreen(),
        ),
      ),
    ],
  );
}

Usuario _usuarioDesdeBloc(BuildContext context) {
  final state = context.read<AuthBloc>().state;
  if (state is AuthSuccess) return state.usuario;
  throw StateError('Usuario no autenticado.');
}

class _RutaErrorScreen extends StatelessWidget {
  const _RutaErrorScreen({required this.ubicacion});

  final String ubicacion;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.explore_off_rounded, size: 64, color: p.primary),
                const SizedBox(height: 16),
                Text(
                  'No pudimos abrir esta pantalla',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'La dirección solicitada no está disponible o el flujo de '
                  'navegación se interrumpió.\n\n$ubicacion',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.inkMuted,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        context.read<AuthBloc>().add(const LogoutRequested()),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Volver al inicio de sesión'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go(AppRoutes.dashboard),
                  child: const Text('Ir al panel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).brightness == Brightness.dark
        ? darkPalette
        : lightPalette;
    return Scaffold(
      body: AppBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandMark(
                size: 64,
                showWordmark: true,
                subtitle: 'PREMIUM CONDOMINIUM OPS',
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    backgroundColor: p.border,
                    valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Adaptador que expone los streams del [AuthBloc] y del [TenantBloc] como
/// [Listenable] para que go_router reevalúe los redirects.
class _AuthStateListenable extends ChangeNotifier {
  _AuthStateListenable(AuthBloc authBloc, TenantBloc tenantBloc) {
    authBloc.stream.listen((_) => notifyListeners());
    tenantBloc.stream.listen((_) => notifyListeners());
  }
}
