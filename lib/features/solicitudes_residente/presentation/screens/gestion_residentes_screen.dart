import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_telefono.dart';
import '../../../../core/utils/formato_texto.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/navegacion_por_rol.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../domain/entities/solicitud_residente.dart';
import '../bloc/historial_pdf_solicitudes_bloc.dart';
import '../bloc/solicitudes_residente_bloc.dart';
import '../widgets/historial_pdf_solicitudes_view.dart';
import '../utils/solicitud_busqueda.dart';

class GestionResidentesScreen extends StatefulWidget {
  const GestionResidentesScreen({super.key});

  @override
  State<GestionResidentesScreen> createState() =>
      _GestionResidentesScreenState();
}

class _GestionResidentesScreenState extends State<GestionResidentesScreen> {
  final _busquedaController = TextEditingController();
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SolicitudesResidenteBloc>().add(
        const SolicitudesResidenteIniciadas(),
      );
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _limpiarBusqueda() {
    _busquedaController.clear();
    setState(() => _busqueda = '');
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  void _cambiarVista(VistaSolicitudes vista) {
    context.read<SolicitudesResidenteBloc>().add(
      VistaSolicitudesCambiada(vista),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return BlocConsumer<SolicitudesResidenteBloc, SolicitudesResidenteState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && actual.mensaje != anterior.mensaje,
      listener: (context, state) {
        final mensaje = state.mensaje;
        if (mensaje == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(mensaje)));
        context.read<SolicitudesResidenteBloc>().add(
          const MensajeSolicitudesLimpiado(),
        );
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
                greeting: 'Gestión de residentes',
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
              body: _Contenido(
                state: state,
                busquedaController: _busquedaController,
                busqueda: _busqueda,
                onBusquedaCambiada: (value) =>
                    setState(() => _busqueda = value),
                onLimpiarBusqueda: _limpiarBusqueda,
              ),
            );
          },
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones(SolicitudesResidenteState state) {
    return [
      AppNavSection(
        title: 'Gestión de residentes',
        subtitle: 'Solicitudes de ingreso del proyecto',
        items: [
          AppNavItem(
            label: 'Pendientes',
            icon: Icons.pending_actions_outlined,
            selected: state.vista == VistaSolicitudes.pendientes,
            onTap: () => _cambiarVista(VistaSolicitudes.pendientes),
          ),
          AppNavItem(
            label: 'Historial',
            icon: Icons.history_rounded,
            selected: state.vista == VistaSolicitudes.historial,
            onTap: () => _cambiarVista(VistaSolicitudes.historial),
          ),
          AppNavItem(
            label: 'Reportes PDF',
            icon: Icons.picture_as_pdf_outlined,
            selected: state.vista == VistaSolicitudes.reportesPdf,
            onTap: () => _cambiarVista(VistaSolicitudes.reportesPdf),
          ),
        ],
      ),
    ];
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.state,
    required this.busquedaController,
    required this.busqueda,
    required this.onBusquedaCambiada,
    required this.onLimpiarBusqueda,
  });

  final SolicitudesResidenteState state;
  final TextEditingController busquedaController;
  final String busqueda;
  final ValueChanged<String> onBusquedaCambiada;
  final VoidCallback onLimpiarBusqueda;

  @override
  Widget build(BuildContext context) {
    if (state.vista == VistaSolicitudes.reportesPdf) {
      return AppContent(
        child: RefreshIndicator(
          onRefresh: () async => context
              .read<HistorialPdfSolicitudesBloc>()
              .add(const HistorialSolicitado()),
          child: const AppScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            children: [
              SectionHeader(
                title: 'Reportes PDF',
                subtitle:
                    'Cada noche se guarda el PDF de las solicitudes del día '
                    'anterior, y el día 1 el del mes anterior completo.',
              ),
              SizedBox(height: AppSpacing.lg),
              HistorialPdfSolicitudesView(),
            ],
          ),
        ),
      );
    }

    final p = context.palette;
    final esPendientes = state.vista == VistaSolicitudes.pendientes;
    final todas = esPendientes ? state.pendientes : state.historial;
    final solicitudes = todas
        .where((solicitud) => solicitudCoincide(solicitud, busqueda))
        .toList();
    final cargando = state.status == SolicitudesResidenteStatus.cargando;
    final conError = state.status == SolicitudesResidenteStatus.error;

    void refrescar() {
      context.read<SolicitudesResidenteBloc>().add(
        esPendientes
            ? const SolicitudesPendientesSolicitadas()
            : const HistorialSolicitudesSolicitado(),
      );
    }

    final children = <Widget>[
      SectionHeader(
        title: esPendientes
            ? 'Solicitudes pendientes'
            : 'Historial de solicitudes',
        subtitle: esPendientes
            ? 'Nuevos residentes esperando aprobación o rechazo'
            : 'Solicitudes decididas recientemente',
        trailing: StatusPill(
          label: esPendientes
              ? '${todas.length} PENDIENTES'
              : '${todas.length} REGISTROS',
          color: p.accent,
          compact: true,
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(
              title: 'Buscar solicitudes',
              subtitle: 'Nombre, RUT, correo, teléfono o unidad',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: busquedaController,
              onChanged: onBusquedaCambiada,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, RUT, correo, teléfono, unidad...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: busqueda.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: onLimpiarBusqueda,
                      ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
    ];

    if (cargando && todas.isEmpty) {
      children.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else if (conError && todas.isEmpty) {
      children.add(
        AppEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'No pudimos cargar las solicitudes',
          message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
          actionLabel: 'Reintentar',
          onAction: refrescar,
        ),
      );
    } else if (todas.isEmpty) {
      children.add(
        AppEmptyState(
          icon: esPendientes ? Icons.inbox_outlined : Icons.history_rounded,
          title: esPendientes
              ? 'No hay solicitudes pendientes'
              : 'Aún no hay solicitudes decididas',
          message: esPendientes
              ? 'Cuando un residente solicite ingreso aparecerá aquí.'
              : 'Las solicitudes aprobadas o rechazadas se mostrarán aquí.',
        ),
      );
    } else if (solicitudes.isEmpty) {
      children.add(
        AppEmptyState(
          icon: Icons.search_off_rounded,
          title: 'Sin resultados',
          message: 'No hay solicitudes que coincidan con la búsqueda.',
          actionLabel: 'Limpiar búsqueda',
          actionIcon: Icons.clear_rounded,
          onAction: onLimpiarBusqueda,
        ),
      );
    } else {
      children.addAll(
        solicitudes.map(
          (solicitud) => _TarjetaSolicitud(
            solicitud: solicitud,
            esPendiente: esPendientes,
          ),
        ),
      );
    }

    return AppContent(
      child: RefreshIndicator(
        onRefresh: () async => refrescar(),
        child: AppScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: children,
        ),
      ),
    );
  }
}

class _TarjetaSolicitud extends StatelessWidget {
  const _TarjetaSolicitud({required this.solicitud, required this.esPendiente});

  final SolicitudResidente solicitud;
  final bool esPendiente;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final principal = solicitud.personaPrincipal;
    final color = solicitud.estado.color(context);
    final identificador = esPendiente
        ? 'Solicitud de ingreso'
        : 'Solicitud decidida';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        onTap: () => _abrirDetalle(context, solicitud),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Icon(solicitud.estado.icono, color: color),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        principal?.nombre ?? 'Sin persona principal',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'RUT ${principal?.rut.orPlaceholder() ?? '—'} · '
                        '${solicitud.unidad}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      identificador,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StatusPill(
                      label: solicitud.estado.etiqueta,
                      color: color,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              children: [
                _dato(
                  context,
                  'Tipo',
                  _etiquetaTipoSolicitud(solicitud.tipoSolicitud),
                ),
                _dato(context, 'Personas', '${solicitud.personas.length}'),
                _dato(context, 'Agrupación', solicitud.agrupacion),
                _dato(context, 'Solicitada', _fechaCorta(solicitud.createdAt)),
                if (solicitud.solicitadoPorNombre != null)
                  _dato(
                    context,
                    'Solicitada por',
                    solicitud.solicitadoPorNombre!,
                  ),
              ],
            ),
            if (solicitud.motivoRechazo != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: p.danger.withValues(alpha: 0.08),
                  borderRadius: AppRadii.smAll,
                  border: Border.all(color: p.danger.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'Motivo: ${solicitud.motivoRechazo}',
                  style: theme.textTheme.bodySmall?.copyWith(color: p.danger),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dato(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: context.palette.inkMuted,
          ),
        ),
        Text(value, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

Future<void> _abrirDetalle(
  BuildContext context,
  SolicitudResidente solicitud,
) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final aprobada = await showDialog<bool>(
    context: context,
    builder: (context) => _DetalleSolicitudDialog(solicitud: solicitud),
  );

  if (aprobada == true && context.mounted) {
    context.read<SolicitudesResidenteBloc>().add(
      SolicitudAprobada(solicitud.id),
    );
  }
}

class _DetalleSolicitudDialog extends StatefulWidget {
  const _DetalleSolicitudDialog({required this.solicitud});

  final SolicitudResidente solicitud;

  @override
  State<_DetalleSolicitudDialog> createState() =>
      _DetalleSolicitudDialogState();
}

class _DetalleSolicitudDialogState extends State<_DetalleSolicitudDialog> {
  final _motivoController = TextEditingController();
  bool _mostrarRechazo = false;

  @override
  void dispose() {
    _motivoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final solicitud = widget.solicitud;
    final pendiente = solicitud.estado == EstadoSolicitud.pendiente;
    final color = solicitud.estado.color(context);

    return AlertDialog(
      title: Text(
        'Solicitud de ${solicitud.personaPrincipal?.nombre ?? 'residente'}',
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SectionHeader(
                      title: 'Resumen de la solicitud',
                      subtitle: 'Datos generales del ingreso',
                    ),
                  ),
                  StatusPill(
                    label: solicitud.estado.etiqueta,
                    color: color,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _FilaDato(etiqueta: 'Unidad', valor: solicitud.unidad),
              _FilaDato(etiqueta: 'Agrupación', valor: solicitud.agrupacion),
              _FilaDato(
                etiqueta: 'Tipo',
                valor: _etiquetaTipoSolicitud(solicitud.tipoSolicitud),
              ),
              _FilaDato(
                etiqueta: 'Origen',
                valor: _etiquetaOrigenSolicitud(solicitud.origen),
              ),
              _FilaDato(
                etiqueta: 'Solicitada',
                valor: _fechaHora(solicitud.createdAt),
              ),
              if (solicitud.solicitadoPorNombre != null)
                _FilaDato(
                  etiqueta: 'Solicitada por',
                  valor: solicitud.solicitadoPorNombre!,
                ),
              if (solicitud.decididoPorNombre != null)
                _FilaDato(
                  etiqueta: 'Decidido por',
                  valor: solicitud.decididoPorNombre!,
                ),
              if (solicitud.decididoAt != null)
                _FilaDato(
                  etiqueta: 'Decidida',
                  valor: _fechaHora(solicitud.decididoAt),
                ),
              if (solicitud.motivoRechazo != null)
                _FilaDato(
                  etiqueta: 'Motivo',
                  valor: solicitud.motivoRechazo!,
                  color: p.danger,
                ),
              const SizedBox(height: AppSpacing.md),
              SectionHeader(
                title: 'Personas',
                subtitle: '${solicitud.personas.length} registradas',
              ),
              const SizedBox(height: AppSpacing.sm),
              ...solicitud.personas.map(
                (persona) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              persona.nombre,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (persona.esPrincipal)
                            StatusPill(
                              label: 'PRINCIPAL',
                              color: p.primary,
                              compact: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _FilaDato(
                        etiqueta: 'RUT',
                        valor: persona.rut.orPlaceholder(),
                      ),
                      _FilaDato(
                        etiqueta: 'Correo',
                        valor: persona.email.orPlaceholder(),
                      ),
                      _FilaDato(
                        etiqueta: 'Teléfono',
                        valor: formatearTelefono(persona.telefono),
                      ),
                      _FilaDato(
                        etiqueta: 'Emergencia',
                        valor:
                            '${persona.nombreEmergencia.orPlaceholder()} · '
                            '${formatearTelefono(persona.telefonoEmergencia)}',
                      ),
                      _FilaDato(
                        etiqueta: 'Vínculo',
                        valor: persona.tipoVinculo,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const SectionHeader(
                title: 'Instalaciones de la unidad',
                subtitle: 'Bodegas y estacionamientos asociados',
              ),
              const SizedBox(height: AppSpacing.sm),
              if (solicitud.instalaciones.isEmpty)
                Text(
                  'La unidad no tiene bodegas ni estacionamientos.',
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                )
              else
                ...solicitud.instalaciones.map(
                  (instalacion) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      instalacion.tipo == 'bodega'
                          ? Icons.warehouse_outlined
                          : Icons.local_parking_outlined,
                      color: p.primary,
                    ),
                    title: Text(instalacion.identificador),
                    subtitle: Text(
                      '${_capitalizar(instalacion.tipo)}'
                      '${instalacion.asignacion != null ? ' · ${instalacion.asignacion}' : ''}',
                    ),
                  ),
                ),
              if (_mostrarRechazo) ...[
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _motivoController,
                  maxLength: 500,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Razones / observaciones',
                    hintText: 'Escribe la razón del rechazo',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (!pendiente)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        if (pendiente && !_mostrarRechazo) ...[
          TextButton(
            onPressed: () => setState(() => _mostrarRechazo = true),
            child: const Text('Rechazar'),
          ),
          FilledButton(
            onPressed: () => _confirmarAceptacion(context),
            child: const Text('Aceptar'),
          ),
        ],
        if (pendiente && _mostrarRechazo) ...[
          TextButton(
            onPressed: () => setState(() => _mostrarRechazo = false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => _rechazar(context),
            style: FilledButton.styleFrom(backgroundColor: p.danger),
            child: const Text('Rechazar'),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmarAceptacion(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar aprobación'),
        content: const Text('¿Verificaste la información correctamente?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );

    if (confirmado == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _rechazar(BuildContext context) {
    final motivo = _motivoController.text.trim();

    if (motivo.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe la razón del rechazo.')),
      );
      return;
    }

    context.read<SolicitudesResidenteBloc>().add(
      SolicitudRechazada(widget.solicitud.id, motivo),
    );
    Navigator.of(context).pop(false);
  }
}

class _FilaDato extends StatelessWidget {
  const _FilaDato({required this.etiqueta, required this.valor, this.color});

  final String etiqueta;
  final String valor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              etiqueta,
              style: theme.textTheme.labelSmall?.copyWith(
                color: context.palette.inkMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

extension _EstadoSolicitudUi on EstadoSolicitud {
  String get etiqueta => switch (this) {
    EstadoSolicitud.pendiente => 'PENDIENTE',
    EstadoSolicitud.aprobada => 'APROBADA',
    EstadoSolicitud.rechazada => 'RECHAZADA',
  };

  IconData get icono => switch (this) {
    EstadoSolicitud.pendiente => Icons.schedule_rounded,
    EstadoSolicitud.aprobada => Icons.check_circle_outline_rounded,
    EstadoSolicitud.rechazada => Icons.cancel_outlined,
  };

  Color color(BuildContext context) => switch (this) {
    EstadoSolicitud.pendiente => context.palette.accent,
    EstadoSolicitud.aprobada => context.palette.success,
    EstadoSolicitud.rechazada => context.palette.danger,
  };
}

String _etiquetaTipoSolicitud(TipoSolicitud tipo) {
  return switch (tipo) {
    TipoSolicitud.propietario => 'Propietario',
    TipoSolicitud.arrendatario => 'Arrendatario',
    TipoSolicitud.residente => 'Residente',
  };
}

String _etiquetaOrigenSolicitud(OrigenSolicitud origen) {
  return switch (origen) {
    OrigenSolicitud.autoregistro => 'Autoregistro',
    OrigenSolicitud.propietario => 'Propietario registrado',
    OrigenSolicitud.conserje => 'Conserje',
    OrigenSolicitud.administrador => 'Administrador',
    OrigenSolicitud.importacion => 'Importación',
    OrigenSolicitud.seeder => 'Seeder',
  };
}

String _capitalizar(String texto) {
  if (texto.isEmpty) return texto;
  return '${texto[0].toUpperCase()}${texto.substring(1)}';
}

String _fechaCorta(String? raw) {
  final fecha = _parseFecha(raw);
  if (fecha == null) return raw ?? '';
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year}';
}

String _fechaHora(String? raw) {
  final fecha = _parseFecha(raw);
  if (fecha == null) return raw ?? '';
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  final hora = fecha.hour.toString().padLeft(2, '0');
  final minuto = fecha.minute.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year} $hora:$minuto';
}

DateTime? _parseFecha(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}
