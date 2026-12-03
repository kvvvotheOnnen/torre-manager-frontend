import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/domain/entities/funcion_dashboard.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/icono_funcion.dart';
import '../../domain/entities/reserva.dart';
import '../bloc/reservas_bloc.dart';
import '../widgets/calendario_reserva_view.dart';
import '../widgets/espacio_reserva_card.dart';
import '../widgets/mini_calendario_solicitudes.dart';
import '../widgets/rechazar_reserva_dialog.dart';
import '../widgets/reserva_card.dart';
import '../widgets/reserva_crear_dialog.dart';
import '../widgets/reserva_detalle_dialog.dart';

enum _SeccionGestion { solicitudes, historial }

enum _FiltroHistorial { todas, aprobadas, rechazadas }

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key});

  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen> {
  bool _esGestor = false;
  bool _puedeSolicitar = false;
  bool _capacidadesListas = false;
  String _firmaCapacidades = '';
  _SeccionGestion _seccionGestion = _SeccionGestion.solicitudes;
  _FiltroHistorial _filtroHistorial = _FiltroHistorial.todas;
  DateTime _mesMiniCalendario = DateTime.now();

  @override
  void initState() {
    super.initState();
    final funciones = context.read<FuncionesDashboardBloc>();
    funciones.add(const FuncionesSolicitadas());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _sincronizar(funciones.state);
    });
  }

  Rol? _rol() {
    final auth = context.read<AuthBloc>().state;
    return auth is AuthSuccess ? auth.usuario.rol : null;
  }

  void _sincronizar(FuncionesDashboardState state) {
    if (!mounted) return;
    if (state.status != FuncionesDashboardStatus.cargado &&
        state.status != FuncionesDashboardStatus.error) {
      return;
    }

    final gestor = _resolverGestor(state);
    final solicitar = _resolverPuedeSolicitar(state);
    final firma = '$gestor|$solicitar';

    if (_capacidadesListas && firma == _firmaCapacidades) return;

    setState(() {
      _esGestor = gestor;
      _puedeSolicitar = solicitar;
      _capacidadesListas = true;
      _firmaCapacidades = firma;
    });

    if (!gestor && !solicitar) return;

    context.read<ReservasBloc>().add(
      ReservasSolicitadas(esGestor: gestor, puedeSolicitar: solicitar),
    );
  }

  bool _resolverGestor(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      final rol = _rol();
      return rol == Rol.superadmin ||
          rol == Rol.administrador ||
          rol == Rol.conserje;
    }

    return state.funciones.any(
      (funcion) =>
          funcion.id == 'reservas_gestionar' ||
          funcion.puede('gestionar'),
    );
  }

  bool _resolverPuedeSolicitar(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      final rol = _rol();
      return rol == Rol.residente ||
          rol == Rol.propietario ||
          rol == Rol.superadmin;
    }

    return state.funciones.any(
      (funcion) =>
          funcion.id == 'reservas_solicitar' ||
          (funcion.ruta == AppRoutes.reservas && !funcion.puede('gestionar')),
    );
  }

  String _nombreUsuario() {
    final auth = context.read<AuthBloc>().state;
    return auth is AuthSuccess ? auth.usuario.nombre : '';
  }

  String _saludo() {
    if (_esGestor && !_puedeSolicitar) {
      return 'Administración de instalaciones extra';
    }
    return 'Reserva de espacios';
  }

  void _moverMesMini(int delta) {
    setState(() {
      _mesMiniCalendario = DateTime(
        _mesMiniCalendario.year,
        _mesMiniCalendario.month + delta,
      );
    });
  }

  Future<void> _crearReserva(DateTime fecha) async {
    final state = context.read<ReservasBloc>().state;
    final espacio = state.calendario?.espacio;
    if (espacio == null) return;

    final datos = await ReservaCrearDialog.mostrar(
      context,
      espacio: espacio,
      fecha: fecha,
      unidades: state.unidades,
      terminos: state.terminos,
      nombreUsuario: _nombreUsuario(),
    );

    if (!mounted || datos == null) return;

    context.read<ReservasBloc>().add(
      ReservaCreadaSolicitada(
        instalacionExtraId: espacio.id,
        unidadPrincipalId: datos.unidadPrincipalId,
        fecha: fecha,
        cantidadPersonas: datos.cantidadPersonas,
        motivo: datos.motivo,
        nombreResponsable: datos.nombreResponsable,
        aceptaTerminos: datos.aceptaTerminos,
      ),
    );
  }

  Future<void> _abrirDetalle(Reserva reserva) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final procesando =
        context.read<ReservasBloc>().state.procesandoId == reserva.id;

    final accion = await ReservaDetalleDialog.mostrar(
      context,
      reserva: reserva,
      esGestor: _esGestor,
      procesando: procesando,
    );

    if (!mounted || accion == null) return;

    switch (accion) {
      case AccionReservaDetalle.aprobar:
        context.read<ReservasBloc>().add(
          ReservaAprobarSolicitada(reserva.id),
        );
      case AccionReservaDetalle.rechazar:
        final motivo = await RechazarReservaDialog.mostrar(
          context,
          reserva: reserva,
        );
        if (!mounted || motivo == null || motivo.trim().isEmpty) return;
        context.read<ReservasBloc>().add(
          ReservaRechazarSolicitada(id: reserva.id, motivo: motivo.trim()),
        );
      case AccionReservaDetalle.cancelar:
        final confirmado = await _confirmarCancelacion(reserva);
        if (!mounted || !confirmado) return;
        context.read<ReservasBloc>().add(
          ReservaCancelarSolicitada(reserva.id),
        );
    }
  }

  Future<bool> _confirmarCancelacion(Reserva reserva) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar reserva'),
        content: Text(
          '¿Confirmas que deseas cancelar la reserva de '
          '${reserva.espacioNombre} para el ${reserva.fecha.day}/'
          '${reserva.fecha.month}/${reserva.fecha.year}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancelar reserva'),
          ),
        ],
      ),
    );

    return resultado ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;
    final funcionesState = context.watch<FuncionesDashboardBloc>().state;
    final location = GoRouterState.of(context).matchedLocation;
    final secciones = _construirSecciones(location, funcionesState.funciones);

    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;
        return AppShell(
          sections: secciones,
          userName: usuario?.nombre ?? '',
          roleLabel: usuario?.rol.name ?? '',
          onLogout: () =>
              context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: _saludo(),
            avatarName: usuario?.nombre ?? '',
            roleLabel: usuario?.rol.name,
            compact: !esEscritorio,
            showThemeToggle: !esEscritorio,
            leading: IconButton(
              tooltip: 'Volver al panel',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go(AppRoutes.dashboard),
            ),
            onLogout: esEscritorio
                ? null
                : () => context.read<AuthBloc>().add(
                    const LogoutRequested(),
                  ),
          ),
          body: BlocListener<FuncionesDashboardBloc, FuncionesDashboardState>(
            listenWhen: (anterior, actual) =>
                anterior.status != actual.status ||
                anterior.funciones != actual.funciones,
            listener: (context, state) => _sincronizar(state),
            child: BlocListener<ReservasBloc, ReservasState>(
              listenWhen: (anterior, actual) =>
                  actual.mensaje != null && actual.mensaje != anterior.mensaje,
              listener: (context, state) {
                final mensaje = state.mensaje;
                if (mensaje == null) return;

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(mensaje)));
                context.read<ReservasBloc>().add(
                  const MensajeReservasConsumido(),
                );
              },
              child: _contenido(context),
            ),
          ),
        );
      },
    );
  }

  Widget _contenido(BuildContext context) {
    if (!_capacidadesListas) {
      return const AppContent(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_esGestor && !_puedeSolicitar) {
      return AppContent(
        child: AppScrollView(
          children: [
            AppEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Módulo no disponible',
              message:
                  'La reserva de espacios comunes no está habilitada para tu '
                  'perfil en este proyecto.',
            ),
          ],
        ),
      );
    }

    return BlocBuilder<ReservasBloc, ReservasState>(
      builder: (context, state) {
        if (state.calendario != null) {
          return AppContent(
            child: AppScrollView(
              children: [
                CalendarioReservaView(
                  calendario: state.calendario,
                  anio: state.anio,
                  mes: state.mes,
                  cargando: state.cargandoCalendario,
                  puedeSolicitar: _puedeSolicitar,
                  onCerrar: () => context.read<ReservasBloc>().add(
                    const CalendarioReservaCerrado(),
                  ),
                  onMesMovido: (delta) => context.read<ReservasBloc>().add(
                    MesReservaMovido(delta),
                  ),
                  onPeriodoCambiado: (anio, mes) =>
                      context.read<ReservasBloc>().add(
                        PeriodoReservaCambiado(anio: anio, mes: mes),
                      ),
                  onDiaDisponible: _crearReserva,
                  onDiaReservado: (dia) {
                    final reserva = dia.reserva;
                    if (reserva != null) _abrirDetalle(reserva);
                  },
                ),
              ],
            ),
          );
        }

        return AppContent(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<ReservasBloc>().add(const ReservasRefrescadas());
            },
            child: AppScrollView(
              children: [
                if (state.cargando && state.espacios.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.tieneError && state.espacios.isEmpty)
                  AppEmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: 'No se pudieron cargar las reservas',
                    message: state.mensaje ?? 'Intenta nuevamente.',
                    actionLabel: 'Reintentar',
                    onAction: () => context.read<ReservasBloc>().add(
                      const ReservasRefrescadas(),
                    ),
                  )
                else ...[
                  if (_esGestor && state.vista == ReservasVista.gestion) ...[
                    MiniCalendarioSolicitudes(
                      reservas: state.reservasGestion,
                      mes: _mesMiniCalendario,
                      onMesMovido: _moverMesMini,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _selectorVistas(context, state),
                  const SizedBox(height: AppSpacing.lg),
                  _cuerpoVista(context, state),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _selectorVistas(BuildContext context, ReservasState state) {
    final pendientes = state.reservasGestion
        .where((reserva) => reserva.estado == EstadoReserva.pendiente)
        .length;
    final historial = state.reservasGestion
        .where((reserva) => reserva.estado != EstadoReserva.pendiente)
        .length;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (_puedeSolicitar)
          _BotonVista(
            icono: Icons.grid_view_outlined,
            etiqueta: 'Reservar',
            activo: state.vista == ReservasVista.espacios,
            onPressed: () => context.read<ReservasBloc>().add(
              const VistaReservasCambiada(ReservasVista.espacios),
            ),
          ),
        if (_puedeSolicitar)
          _BotonVista(
            icono: Icons.event_note_outlined,
            etiqueta: 'Mis reservas',
            activo: state.vista == ReservasVista.misReservas,
            onPressed: () => context.read<ReservasBloc>().add(
              const VistaReservasCambiada(ReservasVista.misReservas),
            ),
          ),
        if (_esGestor) ...[
          _BotonVista(
            icono: Icons.pending_actions_outlined,
            etiqueta: 'Solicitudes',
            contador: pendientes,
            activo:
                state.vista == ReservasVista.gestion &&
                _seccionGestion == _SeccionGestion.solicitudes,
            onPressed: () => _abrirSeccion(
              context,
              state,
              _SeccionGestion.solicitudes,
            ),
          ),
          _BotonVista(
            icono: Icons.history_rounded,
            etiqueta: 'Historial',
            contador: historial,
            activo:
                state.vista == ReservasVista.gestion &&
                _seccionGestion == _SeccionGestion.historial,
            onPressed: () => _abrirSeccion(
              context,
              state,
              _SeccionGestion.historial,
            ),
          ),
        ],
      ],
    );
  }

  void _abrirSeccion(
    BuildContext context,
    ReservasState state,
    _SeccionGestion seccion,
  ) {
    setState(() => _seccionGestion = seccion);
    if (state.vista != ReservasVista.gestion) {
      context.read<ReservasBloc>().add(
        const VistaReservasCambiada(ReservasVista.gestion),
      );
    }
  }

  Widget _cuerpoVista(BuildContext context, ReservasState state) {
    switch (state.vista) {
      case ReservasVista.espacios:
        return _vistaEspacios(context, state);
      case ReservasVista.misReservas:
        return _vistaMisReservas(context, state);
      case ReservasVista.gestion:
        return _vistaGestion(context, state);
    }
  }

  Widget _vistaEspacios(BuildContext context, ReservasState state) {
    if (state.espacios.isEmpty) {
      return const AppEmptyState(
        icon: Icons.meeting_room_outlined,
        title: 'Sin espacios reservables',
        message: 'El administrador aún no ha habilitado espacios comunes.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 1050
            ? 3
            : constraints.maxWidth >= 680
            ? 2
            : 1;
        final ancho =
            (constraints.maxWidth - (columnas - 1) * AppSpacing.md) / columnas;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final espacio in state.espacios)
              SizedBox(
                width: ancho,
                child: EspacioReservaCard(
                  espacio: espacio,
                  onTap: () => context.read<ReservasBloc>().add(
                    EspacioReservaSeleccionado(espacio),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _vistaMisReservas(BuildContext context, ReservasState state) {
    if (state.misReservas.isEmpty) {
      return const AppEmptyState(
        icon: Icons.event_available_outlined,
        title: 'Sin reservas',
        message:
            'Cuando solicites un espacio común, tus reservas aparecerán aquí.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final reserva in state.misReservas) ...[
          ReservaCard(
            reserva: reserva,
            procesando: state.procesandoId == reserva.id,
            onTap: () => _abrirDetalle(reserva),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _vistaGestion(BuildContext context, ReservasState state) {
    final pendientes = state.reservasGestion
        .where((reserva) => reserva.estado == EstadoReserva.pendiente)
        .toList(growable: false);
    final historial = state.reservasGestion
        .where((reserva) => reserva.estado != EstadoReserva.pendiente)
        .toList(growable: false);

    if (_seccionGestion == _SeccionGestion.solicitudes) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Solicitudes pendientes',
            subtitle: '${pendientes.length} solicitud(es) por revisar',
          ),
          const SizedBox(height: AppSpacing.md),
          if (pendientes.isEmpty)
            const AppEmptyState(
              icon: Icons.hourglass_top_rounded,
              title: 'Sin solicitudes pendientes',
              message: 'Las nuevas solicitudes de reserva aparecerán aquí.',
            )
          else
            for (final reserva in pendientes) ...[
              ReservaCard(
                reserva: reserva,
                mostrarSolicitante: true,
                procesando: state.procesandoId == reserva.id,
                onTap: () => _abrirDetalle(reserva),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
        ],
      );
    }

    final aprobadas = historial
        .where((reserva) => reserva.estado == EstadoReserva.aprobada)
        .length;
    final rechazadas = historial
        .where(
          (reserva) =>
              reserva.estado == EstadoReserva.rechazada ||
              reserva.estado == EstadoReserva.cancelada,
        )
        .length;
    final visibles = _historialFiltrado(historial);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Historial',
          subtitle:
              '${historial.length} solicitud(es) aprobadas, rechazadas o '
              'canceladas',
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: Text('Todas (${historial.length})'),
              selected: _filtroHistorial == _FiltroHistorial.todas,
              onSelected: (_) => setState(
                () => _filtroHistorial = _FiltroHistorial.todas,
              ),
            ),
            ChoiceChip(
              label: Text('Aprobadas ($aprobadas)'),
              selected: _filtroHistorial == _FiltroHistorial.aprobadas,
              onSelected: (_) => setState(
                () => _filtroHistorial = _FiltroHistorial.aprobadas,
              ),
            ),
            ChoiceChip(
              label: Text('Rechazadas ($rechazadas)'),
              selected: _filtroHistorial == _FiltroHistorial.rechazadas,
              onSelected: (_) => setState(
                () => _filtroHistorial = _FiltroHistorial.rechazadas,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (visibles.isEmpty)
          AppEmptyState(
            icon: _iconoHistorial(),
            title: _tituloHistorialVacio(),
            message: _mensajeHistorialVacio(),
          )
        else
          for (final reserva in visibles) ...[
            ReservaCard(
              reserva: reserva,
              mostrarSolicitante: true,
              procesando: state.procesandoId == reserva.id,
              onTap: () => _abrirDetalle(reserva),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }

  List<Reserva> _historialFiltrado(List<Reserva> historial) {
    return switch (_filtroHistorial) {
      _FiltroHistorial.todas => historial,
      _FiltroHistorial.aprobadas => historial
          .where((reserva) => reserva.estado == EstadoReserva.aprobada)
          .toList(growable: false),
      _FiltroHistorial.rechazadas => historial
          .where(
            (reserva) =>
                reserva.estado == EstadoReserva.rechazada ||
                reserva.estado == EstadoReserva.cancelada,
          )
          .toList(growable: false),
    };
  }

  IconData _iconoHistorial() {
    return switch (_filtroHistorial) {
      _FiltroHistorial.todas => Icons.history_rounded,
      _FiltroHistorial.aprobadas => Icons.check_circle_outline_rounded,
      _FiltroHistorial.rechazadas => Icons.cancel_outlined,
    };
  }

  String _tituloHistorialVacio() {
    return switch (_filtroHistorial) {
      _FiltroHistorial.todas => 'Sin historial',
      _FiltroHistorial.aprobadas => 'Sin reservas aprobadas',
      _FiltroHistorial.rechazadas => 'Sin solicitudes rechazadas',
    };
  }

  String _mensajeHistorialVacio() {
    return switch (_filtroHistorial) {
      _FiltroHistorial.todas =>
        'Las solicitudes aprobadas y rechazadas aparecerán aquí.',
      _FiltroHistorial.aprobadas =>
        'Las reservas aprobadas se conservarán en esta categoría.',
      _FiltroHistorial.rechazadas =>
        'Aquí verás las solicitudes rechazadas y las reservas canceladas.',
    };
  }

  List<AppNavSection> _construirSecciones(
    String location,
    List<FuncionDashboard> funciones,
  ) {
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
                  selected: location == funcion.ruta,
                  onTap: () => abrirFuncionDashboard(context, funcion),
                ),
              )
              .toList(),
        ),
    ];
  }
}

class _BotonVista extends StatelessWidget {
  const _BotonVista({
    required this.icono,
    required this.etiqueta,
    required this.activo,
    required this.onPressed,
    this.contador = 0,
  });

  final IconData icono;
  final String etiqueta;
  final bool activo;
  final VoidCallback onPressed;
  final int contador;

  @override
  Widget build(BuildContext context) {
    final iconoWidget = contador > 0
        ? Badge.count(count: contador, child: Icon(icono, size: 18))
        : Icon(icono, size: 18);

    if (activo) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: iconoWidget,
        label: Text(etiqueta),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: iconoWidget,
      label: Text(etiqueta),
    );
  }
}
