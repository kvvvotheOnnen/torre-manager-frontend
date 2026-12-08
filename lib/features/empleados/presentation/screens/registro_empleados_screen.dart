import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/widgets/navegacion_por_rol.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../bloc/empleados_bloc.dart';
import '../widgets/empleado_form_dialog.dart';
import '../widgets/tarjeta_empleado.dart';
import '../widgets/tarjeta_historial_empleado.dart';

class RegistroEmpleadosScreen extends StatefulWidget {
  const RegistroEmpleadosScreen({super.key});

  @override
  State<RegistroEmpleadosScreen> createState() =>
      _RegistroEmpleadosScreenState();
}

class _RegistroEmpleadosScreenState extends State<RegistroEmpleadosScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EmpleadosBloc>().add(const EmpleadosSolicitados());
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  void _cambiarVista(VistaEmpleados vista) {
    context.read<EmpleadosBloc>().add(VistaEmpleadosCambiada(vista));
  }

  Future<void> _abrirFormulario() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final datos = await EmpleadoFormDialog.mostrar(context);
    if (datos == null || !mounted) return;

    context.read<EmpleadosBloc>().add(
      CrearEmpleadoSolicitado(
        nombreCompleto: datos.nombreCompleto,
        ocupacion: datos.ocupacion,
        rut: datos.rut,
        telefono: datos.telefono,
        telefonoEmergencia: datos.telefonoEmergencia,
      ),
    );
  }

  Future<void> _confirmarEliminacion(String id, String nombre) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar trabajador'),
        content: Text(
          '¿Confirmas que deseas eliminar a $nombre de este proyecto? '
          'La acción quedará registrada en el historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      context.read<EmpleadosBloc>().add(EmpleadoEliminadoSolicitado(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return BlocConsumer<EmpleadosBloc, EmpleadosState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && actual.mensaje != anterior.mensaje,
      listener: (context, state) {
        final mensaje = state.mensaje;
        if (mensaje == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(mensaje)));
        context.read<EmpleadosBloc>().add(const MensajeEmpleadosConsumido());
      },
      builder: (context, state) {
        final noLeidas = context.watch<NotificacionesBloc>().state.noLeidas;

        return LayoutBuilder(
          builder: (context, constraints) {
            final esEscritorio = constraints.maxWidth >= 900;

            return AppShell(
              sections: seccionesNavegacionPorRol(
                context,
                usuario: usuario,
                location: GoRouterState.of(context).matchedLocation,
                extras: _construirSecciones(state),
              ),
              userName: usuario.nombre,
              roleLabel: usuario.rol.name,
              onLogout: () =>
                  context.read<AuthBloc>().add(const LogoutRequested()),
              topBar: AppTopBar(
                greeting: 'Registro de otros empleados',
                avatarName: usuario.nombre,
                roleLabel: usuario.rol.name,
                compact: !esEscritorio,
                showThemeToggle: !esEscritorio,
                leading: IconButton(
                  tooltip: 'Volver al panel',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.go(AppRoutes.dashboard),
                ),
                notificationsCount: noLeidas,
                onNotifications: _notificaciones,
                onLogout: esEscritorio
                    ? null
                    : () =>
                          context.read<AuthBloc>().add(const LogoutRequested()),
              ),
              body: _contenido(state),
            );
          },
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones(EmpleadosState state) {
    return [
      AppNavSection(
        title: 'Registro de otros empleados',
        subtitle: 'Personal de aseo, jardinería y otros',
        items: [
          AppNavItem(
            label: 'Trabajadores',
            icon: Icons.cleaning_services_outlined,
            selected: state.vista == VistaEmpleados.trabajadores,
            onTap: () => _cambiarVista(VistaEmpleados.trabajadores),
          ),
          AppNavItem(
            label: 'Historial',
            icon: Icons.history_rounded,
            selected: state.vista == VistaEmpleados.historial,
            onTap: () => _cambiarVista(VistaEmpleados.historial),
          ),
        ],
      ),
    ];
  }

  Widget _contenido(EmpleadosState state) {
    final esHistorial = state.vista == VistaEmpleados.historial;

    return AppContent(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<EmpleadosBloc>().add(const EmpleadosSolicitados());
        },
        child: AppScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: esHistorial
              ? _contenidoHistorial(state)
              : _contenidoTrabajadores(state),
        ),
      ),
    );
  }

  List<Widget> _contenidoTrabajadores(EmpleadosState state) {
    final children = <Widget>[
      SectionHeader(
        title: 'Trabajadores',
        subtitle:
            '${state.empleados.length} trabajadores · Personal de aseo, '
            'jardinería y otros servicios',
      ),
      const SizedBox(height: AppSpacing.lg),
      Center(
        child: FilledButton.icon(
          onPressed: state.ocupado ? null : _abrirFormulario,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Agregar trabajador'),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
    ];

    if (state.cargando && state.empleados.isEmpty) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      return children;
    }

    if (state.tieneError && state.empleados.isEmpty) {
      children.add(
        AppEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'No pudimos cargar los trabajadores',
          message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
          actionLabel: 'Reintentar',
          onAction: () =>
              context.read<EmpleadosBloc>().add(const EmpleadosSolicitados()),
        ),
      );
      return children;
    }

    if (state.empleados.isEmpty) {
      children.add(
        AppEmptyState(
          icon: Icons.cleaning_services_outlined,
          title: 'Aún no hay trabajadores registrados',
          message:
              'Agrega al personal de aseo, jardinería u otros empleados del '
              'recinto con el botón superior.',
        ),
      );
      return children;
    }

    children.addAll(
      state.empleados.map(
        (empleado) => TarjetaEmpleado(
          key: ValueKey(empleado.id),
          empleado: empleado,
          ocupado: state.ocupado,
          onActualizarSueldo: (monto) => context.read<EmpleadosBloc>().add(
            SueldoEmpleadoActualizado(id: empleado.id, sueldoBruto: monto),
          ),
          onEliminar: () =>
              _confirmarEliminacion(empleado.id, empleado.nombreCompleto),
        ),
      ),
    );

    return children;
  }

  List<Widget> _contenidoHistorial(EmpleadosState state) {
    final p = context.palette;
    final children = <Widget>[
      SectionHeader(
        title: 'Historial',
        subtitle: 'Altas, cambios de sueldo y eliminaciones',
        trailing: StatusPill(
          label: '${state.historial.length} REGISTROS',
          color: p.accent,
          compact: true,
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
    ];

    if (state.cargando && state.historial.isEmpty) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
      return children;
    }

    if (state.historial.isEmpty) {
      children.add(
        AppEmptyState(
          icon: Icons.history_rounded,
          title: 'Aún no hay historial',
          message:
              'Las altas, cambios de sueldo y eliminaciones aparecerán aquí.',
          actionLabel: 'Actualizar',
          onAction: () =>
              context.read<EmpleadosBloc>().add(const EmpleadosSolicitados()),
        ),
      );
      return children;
    }

    children.addAll(
      state.historial.map(
        (registro) => TarjetaHistorialEmpleado(
          key: ValueKey(registro.id),
          registro: registro,
        ),
      ),
    );

    return children;
  }
}
