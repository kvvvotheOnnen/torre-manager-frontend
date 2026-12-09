import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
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
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/navegacion_por_rol.dart';
import '../../domain/entities/bloqueo_reserva.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../../domain/entities/reserva.dart';
import '../bloc/reservas_bloc.dart';
import '../utils/fecha_reserva.dart';
import '../widgets/aprobar_reserva_dialog.dart';
import '../widgets/bloquear_dia_dialog.dart';
import '../widgets/calendario_reserva_view.dart';
import '../widgets/desbloquear_dia_dialog.dart';
import '../widgets/mini_calendario_solicitudes.dart';
import '../widgets/precio_referencia_dialog.dart';
import '../widgets/rechazar_reserva_dialog.dart';
import '../widgets/reserva_card.dart';
import '../widgets/reserva_crear_dialog.dart';
import '../widgets/reserva_detalle_dialog.dart';

enum _SeccionGestion { solicitudes, historial, precios, bloqueos }

enum _FiltroHistorial { todas, aprobadas, rechazadas }

class ReservasScreen extends StatefulWidget {
  const ReservasScreen({super.key});

  @override
  State<ReservasScreen> createState() => _ReservasScreenState();
}

class _ReservasScreenState extends State<ReservasScreen>
    with WidgetsBindingObserver {
  bool _esGestor = false;
  bool _puedeSolicitar = false;
  bool _puedeConfigurarPrecio = false;
  bool _puedeBloquearDias = false;
  bool _capacidadesListas = false;
  String _firmaCapacidades = '';
  _SeccionGestion _seccionGestion = _SeccionGestion.solicitudes;
  _FiltroHistorial _filtroHistorial = _FiltroHistorial.todas;
  DateTime _mesMiniCalendario = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final funciones = context.read<FuncionesDashboardBloc>();
    funciones.add(const FuncionesSolicitadas());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _sincronizar(funciones.state);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<ReservasBloc>().add(const ReservasRefrescadas());
    }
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
    final configurarPrecio = _resolverPuedeConfigurarPrecio(state);
    final bloquearDias = _resolverPuedeBloquearDias(state);
    final firma = '$gestor|$solicitar|$configurarPrecio|$bloquearDias';

    if (_capacidadesListas && firma == _firmaCapacidades) return;

    setState(() {
      _esGestor = gestor;
      _puedeSolicitar = solicitar;
      _puedeConfigurarPrecio = configurarPrecio;
      _puedeBloquearDias = bloquearDias;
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
          funcion.id == 'reservas_gestionar' || funcion.puede('gestionar'),
    );
  }

  bool _resolverPuedeConfigurarPrecio(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      return _rol() == Rol.administrador || _rol() == Rol.superadmin;
    }

    return state.funciones.any((funcion) => funcion.puede('configurar_precio'));
  }

  bool _resolverPuedeBloquearDias(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      return _rol() == Rol.administrador || _rol() == Rol.superadmin;
    }

    return state.funciones.any((funcion) => funcion.puede('bloquear_dias'));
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
        final monto = await AprobarReservaDialog.mostrar(
          context,
          reserva: reserva,
          precioReferencia: _precioReferenciaEspacio(reserva.espacioId),
        );
        if (!mounted || monto == null) return;
        context.read<ReservasBloc>().add(
          ReservaAprobarSolicitada(id: reserva.id, monto: monto),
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
        context.read<ReservasBloc>().add(ReservaCancelarSolicitada(reserva.id));
      case AccionReservaDetalle.pagar:
        context.read<ReservasBloc>().add(ReservaPagoSolicitado(reserva.id));
    }
  }

  int _precioReferenciaEspacio(String espacioId) {
    for (final espacio in context.read<ReservasBloc>().state.espacios) {
      if (espacio.id == espacioId) return espacio.precioReferencia;
    }
    return 0;
  }

  Future<void> _abrirWebpay(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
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
    final secciones = usuario == null
        ? const <AppNavSection>[]
        : seccionesNavegacionPorRol(
            context,
            usuario: usuario,
            location: location,
            funciones: funcionesState.funciones,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;
        return AppShell(
          sections: secciones,
          userName: usuario?.nombre ?? '',
          roleLabel: usuario?.rol.name ?? '',
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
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
                : () => context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          body: BlocListener<FuncionesDashboardBloc, FuncionesDashboardState>(
            listenWhen: (anterior, actual) =>
                anterior.status != actual.status ||
                anterior.funciones != actual.funciones,
            listener: (context, state) => _sincronizar(state),
            child: BlocListener<ReservasBloc, ReservasState>(
              listenWhen: (anterior, actual) =>
                  (actual.mensaje != null &&
                      actual.mensaje != anterior.mensaje) ||
                  (actual.redirectUrlPago != null &&
                      actual.redirectUrlPago != anterior.redirectUrlPago),
              listener: (context, state) {
                final redirectUrl = state.redirectUrlPago;
                if (redirectUrl != null) {
                  context.read<ReservasBloc>().add(
                    const ReservaPagoRedirectConsumido(),
                  );
                  _abrirWebpay(redirectUrl);
                }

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
            icono: Icons.calendar_month_outlined,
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
            onPressed: () =>
                _abrirSeccion(context, state, _SeccionGestion.solicitudes),
          ),
          _BotonVista(
            icono: Icons.history_rounded,
            etiqueta: 'Historial',
            contador: historial,
            activo:
                state.vista == ReservasVista.gestion &&
                _seccionGestion == _SeccionGestion.historial,
            onPressed: () =>
                _abrirSeccion(context, state, _SeccionGestion.historial),
          ),
        ],
        if (_puedeConfigurarPrecio)
          _BotonVista(
            icono: Icons.price_change_outlined,
            etiqueta: 'Precios',
            activo:
                state.vista == ReservasVista.gestion &&
                _seccionGestion == _SeccionGestion.precios,
            onPressed: () =>
                _abrirSeccion(context, state, _SeccionGestion.precios),
          ),
        if (_puedeBloquearDias)
          _BotonVista(
            icono: Icons.event_busy_outlined,
            etiqueta: 'Bloqueos',
            activo:
                state.vista == ReservasVista.gestion &&
                _seccionGestion == _SeccionGestion.bloqueos,
            onPressed: () =>
                _abrirSeccion(context, state, _SeccionGestion.bloqueos),
          ),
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

    if (seccion == _SeccionGestion.bloqueos) {
      final bloc = context.read<ReservasBloc>();
      final espacio = state.espacios.isEmpty ? null : state.espacios.first;
      if (espacio != null &&
          (state.calendario == null ||
              state.calendario!.espacio.id != espacio.id)) {
        bloc.add(EspacioReservaSeleccionado(espacio));
      }
      bloc.add(const BloqueosSolicitados());
    }
  }

  Widget _cuerpoVista(BuildContext context, ReservasState state) {
    switch (state.vista) {
      case ReservasVista.espacios:
        return _vistaCalendario(context, state);
      case ReservasVista.misReservas:
        return _vistaMisReservas(context, state);
      case ReservasVista.gestion:
        if (_seccionGestion == _SeccionGestion.precios) {
          return _vistaPrecios(context, state);
        }
        if (_seccionGestion == _SeccionGestion.bloqueos) {
          return _vistaBloqueos(context, state);
        }
        return _vistaGestion(context, state);
    }
  }

  Widget _vistaPrecios(BuildContext context, ReservasState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Precios de referencia',
          subtitle: 'Define el cobro por defecto de cada espacio reservable.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.espacios.isEmpty)
          const AppEmptyState(
            icon: Icons.price_change_outlined,
            title: 'Sin espacios reservables',
            message: 'Aún no hay instalaciones configuradas para reservar.',
          )
        else
          for (final espacio in state.espacios) ...[
            _TarjetaPrecioEspacio(
              espacio: espacio,
              onEditar: () async {
                final bloc = context.read<ReservasBloc>();
                final precio = await PrecioReferenciaDialog.mostrar(
                  context,
                  espacio: espacio,
                );
                if (!mounted || precio == null) return;
                bloc.add(
                  ReservaPrecioReferenciaActualizado(
                    espacioId: espacio.id,
                    precioReferencia: precio,
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }

  Widget _vistaCalendario(BuildContext context, ReservasState state) {
    if (state.espacios.isEmpty) {
      return const AppEmptyState(
        icon: Icons.meeting_room_outlined,
        title: 'Sin espacios reservables',
        message: 'El administrador aún no ha habilitado espacios comunes.',
      );
    }

    final calendario = state.calendario;
    if (calendario == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return CalendarioReservaView(
      calendario: calendario,
      espacios: state.espacios,
      anio: state.anio,
      mes: state.mes,
      cargando: state.cargandoCalendario,
      puedeSolicitar: _puedeSolicitar,
      onMesMovido: (delta) =>
          context.read<ReservasBloc>().add(MesReservaMovido(delta)),
      onPeriodoCambiado: (anio, mes) => context.read<ReservasBloc>().add(
        PeriodoReservaCambiado(anio: anio, mes: mes),
      ),
      onDiaDisponible: _crearReserva,
      onDiaReservado: (dia) {
        final reserva = dia.reserva;
        if (reserva != null) _abrirDetalle(reserva);
      },
      onEspacioCambiado: (espacio) =>
          context.read<ReservasBloc>().add(EspacioReservaSeleccionado(espacio)),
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

  Widget _vistaBloqueos(BuildContext context, ReservasState state) {
    if (state.espacios.isEmpty) {
      return const AppEmptyState(
        icon: Icons.meeting_room_outlined,
        title: 'Sin espacios reservables',
        message: 'No hay instalaciones disponibles para bloquear.',
      );
    }

    final calendario = state.calendario;
    if (calendario == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Bloqueo de días',
          subtitle:
              'Bloquea un día disponible o desbloquea uno bloqueado. El '
              'residente no verá el motivo.',
        ),
        const SizedBox(height: AppSpacing.md),
        CalendarioReservaView(
          calendario: calendario,
          espacios: state.espacios,
          anio: state.anio,
          mes: state.mes,
          cargando: state.cargandoCalendario,
          puedeSolicitar: false,
          modoBloqueo: true,
          onMesMovido: (delta) =>
              context.read<ReservasBloc>().add(MesReservaMovido(delta)),
          onPeriodoCambiado: (anio, mes) => context.read<ReservasBloc>().add(
            PeriodoReservaCambiado(anio: anio, mes: mes),
          ),
          onDiaDisponible: (_) {},
          onDiaReservado: (dia) {
            final reserva = dia.reserva;
            if (reserva != null) _abrirDetalle(reserva);
          },
          onDiaBloquear: _bloquearDia,
          onDiaDesbloquear: _desbloquearDia,
          onEspacioCambiado: (espacio) => context.read<ReservasBloc>().add(
            EspacioReservaSeleccionado(espacio),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(
          title: 'Historial de bloqueos',
          subtitle: 'Registro de días bloqueados y desbloqueados.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.cargandoBloqueos && state.bloqueos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.bloqueos.isEmpty)
          const AppEmptyState(
            icon: Icons.event_busy_outlined,
            title: 'Sin bloqueos registrados',
            message: 'Los bloqueos y desbloqueos aparecerán aquí.',
          )
        else
          for (final bloqueo in state.bloqueos) ...[
            _TarjetaBloqueo(
              bloqueo: bloqueo,
              procesando: state.procesandoBloqueoId != null,
              onDesbloquear: () => _desbloquearBloqueo(bloqueo),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }

  Future<void> _bloquearDia(DateTime fecha) async {
    final estado = context.read<ReservasBloc>().state;
    final espacio = estado.calendario?.espacio;
    if (espacio == null) return;

    final motivo = await BloquearDiaDialog.mostrar(
      context,
      espacio: espacio,
      fecha: fecha,
    );
    if (!mounted || motivo == null || motivo.trim().isEmpty) return;

    context.read<ReservasBloc>().add(
      BloqueoDiaSolicitado(
        espacioId: espacio.id,
        fecha: fecha,
        motivo: motivo.trim(),
      ),
    );
  }

  Future<void> _desbloquearDia(DiaCalendario dia) async {
    final bloqueo = dia.bloqueo;
    if (bloqueo == null) return;
    await _desbloquearBloqueo(bloqueo);
  }

  Future<void> _desbloquearBloqueo(BloqueoReserva bloqueo) async {
    final confirmado = await DesbloquearDiaDialog.mostrar(
      context,
      bloqueo: bloqueo,
    );
    if (!mounted || !confirmado) return;

    context.read<ReservasBloc>().add(DesbloqueoDiaSolicitado(bloqueo.id));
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
              reserva.estado == EstadoReserva.cancelada ||
              reserva.estado == EstadoReserva.expirada,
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
              onSelected: (_) =>
                  setState(() => _filtroHistorial = _FiltroHistorial.todas),
            ),
            ChoiceChip(
              label: Text('Aprobadas ($aprobadas)'),
              selected: _filtroHistorial == _FiltroHistorial.aprobadas,
              onSelected: (_) =>
                  setState(() => _filtroHistorial = _FiltroHistorial.aprobadas),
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
      _FiltroHistorial.aprobadas =>
        historial
            .where((reserva) => reserva.estado == EstadoReserva.aprobada)
            .toList(growable: false),
      _FiltroHistorial.rechazadas =>
        historial
            .where(
              (reserva) =>
                  reserva.estado == EstadoReserva.rechazada ||
                  reserva.estado == EstadoReserva.cancelada ||
                  reserva.estado == EstadoReserva.expirada,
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

class _TarjetaPrecioEspacio extends StatelessWidget {
  const _TarjetaPrecioEspacio({
    required this.espacio,
    required this.onEditar,
  });

  final EspacioReservable espacio;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.accent.withValues(alpha: 0.12),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(Icons.meeting_room_outlined, color: p.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  espacio.nombre,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Capacidad: ${espacio.capacidad} personas',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                espacio.precioReferencia > 0
                    ? formatearPrecio(espacio.precioReferencia)
                    : 'Sin cobro',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Precio de referencia',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Editar precio',
            onPressed: onEditar,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}

class _TarjetaBloqueo extends StatelessWidget {
  const _TarjetaBloqueo({
    required this.bloqueo,
    required this.procesando,
    required this.onDesbloquear,
  });

  final BloqueoReserva bloqueo;
  final bool procesando;
  final VoidCallback onDesbloquear;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = bloqueo.activo ? p.accent : p.inkMuted;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(Icons.event_busy_outlined, color: color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bloqueo.espacioNombre} · '
                      '${fechaCortaReserva(bloqueo.fecha)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bloqueo.motivo,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: p.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Text(
                  bloqueo.activo ? 'Bloqueado' : 'Desbloqueado',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _DatoBloqueo(
                icono: Icons.person_outline_rounded,
                texto: bloqueo.creadoPorNombre ?? 'Administrador',
              ),
              if (bloqueo.creadoEn != null)
                _DatoBloqueo(
                  icono: Icons.schedule_rounded,
                  texto: fechaCortaHoraReserva(bloqueo.creadoEn!),
                ),
              if (!bloqueo.activo && bloqueo.desbloqueadoEn != null)
                _DatoBloqueo(
                  icono: Icons.lock_open_rounded,
                  texto:
                      'Desbloqueado ${fechaCortaHoraReserva(bloqueo.desbloqueadoEn!)}',
                ),
            ],
          ),
          if (bloqueo.activo) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: procesando ? null : onDesbloquear,
                icon: const Icon(Icons.lock_open_rounded, size: 18),
                label: const Text('Desbloquear'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DatoBloqueo extends StatelessWidget {
  const _DatoBloqueo({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 14, color: p.inkMuted),
        const SizedBox(width: 4),
        Text(
          texto,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: p.inkMuted),
        ),
      ],
    );
  }
}
