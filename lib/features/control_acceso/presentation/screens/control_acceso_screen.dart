import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/services/exportador_operaciones_pdf_service.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../domain/entities/acceso.dart';
import '../../domain/entities/estado_visita.dart';
import '../../domain/entities/visita.dart';
import '../bloc/control_acceso_bloc.dart';
import '../widgets/acceso_card.dart';
import '../widgets/configuracion_control_acceso_form.dart';
import '../widgets/crear_visita_dialog.dart';
import '../widgets/estacionamiento_card.dart';
import '../widgets/operacion_visita_tile.dart';
import '../widgets/registrar_acceso_dialog.dart';
import '../widgets/registrar_salida_dialog.dart';
import '../widgets/visita_card.dart';

enum _VistaControlAcceso {
  misVisitas,
  accesos,
  visitasPasadas,
  estacionamientos,
  configuracion,
}

class ControlAccesoScreen extends StatefulWidget {
  const ControlAccesoScreen({super.key, this.vistaInicial});

  final String? vistaInicial;

  @override
  State<ControlAccesoScreen> createState() => _ControlAccesoScreenState();
}

class _ControlAccesoScreenState extends State<ControlAccesoScreen> {
  bool _capacidadesListas = false;
  String _firmaCapacidades = '';
  bool _puedeMisVisitas = false;
  bool _puedeBitacora = false;
  bool _puedeRegistrar = false;
  bool _puedeConfigurar = false;
  _VistaControlAcceso _vista = _VistaControlAcceso.misVisitas;
  final _busquedaPasadasController = TextEditingController();
  String _busquedaPasadas = '';
  EstadoVisita? _filtroEstadoPasadas;

  @override
  void dispose() {
    _busquedaPasadasController.dispose();
    super.dispose();
  }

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

    final permisos = _resolverPermisos(state);
    final firma = '${permisos.$1}|${permisos.$2}|${permisos.$3}|${permisos.$4}';
    if (_capacidadesListas && firma == _firmaCapacidades) return;

    setState(() {
      _puedeMisVisitas = permisos.$1;
      _puedeBitacora = permisos.$2;
      _puedeRegistrar = permisos.$3;
      _puedeConfigurar = permisos.$4;
      _capacidadesListas = true;
      _firmaCapacidades = firma;
      _vista = _vistaInicial(permisos.$1, permisos.$2);
    });

    context.read<ControlAccesoBloc>().add(
      ControlAccesoIniciado(
        puedeMisVisitas: permisos.$1,
        puedeBitacora: permisos.$2,
        puedeRegistrar: permisos.$3,
        puedeConfigurar: permisos.$4,
      ),
    );
  }

  (bool, bool, bool, bool) _resolverPermisos(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      final rol = _rol();
      return switch (rol) {
        Rol.superadmin => (true, true, true, true),
        Rol.administrador => (false, true, true, true),
        Rol.conserje => (false, true, true, false),
        Rol.propietario || Rol.residente => (true, false, false, false),
        _ => (false, false, false, false),
      };
    }

    final funciones = state.funciones;
    final misVisitas = funciones.any(
      (funcion) =>
          funcion.id == 'control_acceso_propio' ||
          (funcion.ruta == AppRoutes.controlAcceso &&
              funcion.capacidades.contains('control_acceso.mis_visitas')),
    );
    final bitacora = funciones.any(
      (funcion) =>
          funcion.id == 'control_acceso_bitacora' ||
          (funcion.ruta == AppRoutes.controlAcceso &&
              funcion.capacidades.contains('control_acceso.bitacora')),
    );
    final registrar = funciones.any((funcion) => funcion.puede('registrar'));
    final configurar = funciones.any((funcion) => funcion.puede('configurar'));

    return (misVisitas, bitacora, registrar, configurar);
  }

  _VistaControlAcceso _vistaInicial(bool misVisitas, bool bitacora) {
    final solicitada = widget.vistaInicial;
    if (solicitada == 'mis_visitas' && misVisitas) {
      return _VistaControlAcceso.misVisitas;
    }
    if (solicitada == 'bitacora' && bitacora) {
      return _VistaControlAcceso.accesos;
    }
    if (bitacora) return _VistaControlAcceso.accesos;
    return _VistaControlAcceso.misVisitas;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;
    final funcionesState = context.watch<FuncionesDashboardBloc>().state;
    final location = GoRouterState.of(context).matchedLocation;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ShellFunciones(
      usuario: usuario,
      funciones: funcionesState.funciones,
      location: location,
      titulo: 'Control de acceso',
      body: BlocListener<FuncionesDashboardBloc, FuncionesDashboardState>(
        listenWhen: (anterior, actual) =>
            anterior.status != actual.status ||
            anterior.funciones != actual.funciones,
        listener: (context, state) => _sincronizar(state),
        child: BlocListener<ControlAccesoBloc, ControlAccesoState>(
          listenWhen: (anterior, actual) =>
              actual.mensaje != null && actual.mensaje != anterior.mensaje,
          listener: (context, state) {
            final mensaje = state.mensaje;
            if (mensaje == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(mensaje)));
            context.read<ControlAccesoBloc>().add(
              const MensajeControlAccesoConsumido(),
            );
          },
          child: _contenido(context),
        ),
      ),
    );
  }

  Widget _contenido(BuildContext context) {
    if (!_capacidadesListas) {
      return const AppContent(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_puedeMisVisitas && !_puedeBitacora) {
      return AppContent(
        child: AppScrollView(
          children: const [
            AppEmptyState(
              icon: Icons.security_outlined,
              title: 'Módulo no disponible',
              message: 'El control de acceso no está habilitado para tu perfil en este proyecto.',
            ),
          ],
        ),
      );
    }

    return BlocBuilder<ControlAccesoBloc, ControlAccesoState>(
      builder: (context, state) {
        if (state.status == ControlAccesoStatus.cargando &&
            state.misVisitas.isEmpty &&
            state.accesos.isEmpty) {
          return const AppContent(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.tieneError &&
            state.misVisitas.isEmpty &&
            state.accesos.isEmpty) {
          return AppContent(
            child: AppScrollView(
              children: [
                AppEmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: 'No se pudo cargar el módulo',
                  message: state.mensaje,
                  actionLabel: 'Reintentar',
                  onAction: () => context.read<ControlAccesoBloc>().add(
                    const ControlAccesoRefrescado(),
                  ),
                ),
              ],
            ),
          );
        }

        return AppContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: _selectorVistas(),
              ),
              Expanded(child: _vistaContenido(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _selectorVistas() {
    final opciones = <(_VistaControlAcceso, String, IconData)>[
      if (_puedeMisVisitas)
        (_VistaControlAcceso.misVisitas, 'Mis visitas', Icons.badge_outlined),
      if (_puedeBitacora)
        (_VistaControlAcceso.accesos, 'Accesos', Icons.login_rounded),
      if (_puedeBitacora)
        (
          _VistaControlAcceso.visitasPasadas,
          'Visitas pasadas',
          Icons.history_rounded,
        ),
      if (_puedeBitacora)
        (
          _VistaControlAcceso.estacionamientos,
          'Estacionamientos',
          Icons.local_parking_outlined,
        ),
      if (_puedeConfigurar)
        (
          _VistaControlAcceso.configuracion,
          'Configuración',
          Icons.settings_outlined,
        ),
    ];

    if (!opciones.any((opcion) => opcion.$1 == _vista)) {
      _vista = opciones.first.$1;
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: opciones
          .map(
            (opcion) => ChoiceChip(
              selected: _vista == opcion.$1,
              avatar: Icon(opcion.$3, size: 16),
              label: Text(opcion.$2),
              onSelected: (_) => setState(() => _vista = opcion.$1),
            ),
          )
          .toList(growable: false),
    );
  }

  Widget _vistaContenido(BuildContext context, ControlAccesoState state) {
    return switch (_vista) {
      _VistaControlAcceso.misVisitas => _misVisitas(context, state),
      _VistaControlAcceso.accesos => _accesos(context, state),
      _VistaControlAcceso.visitasPasadas => _visitasPasadas(context, state),
      _VistaControlAcceso.estacionamientos => _estacionamientos(state),
      _VistaControlAcceso.configuracion => _configuracion(context, state),
    };
  }

  Widget _misVisitas(BuildContext context, ControlAccesoState state) {
    return AppScrollView(
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Mis visitas',
                subtitle: 'Visitantes autorizados por ti.',
              ),
            ),
            FilledButton.icon(
              onPressed: state.procesando ? null : () => _crearVisita(state),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nueva visita'),
            ),
          ],
        ),
        if (state.misVisitas.isEmpty)
          const AppEmptyState(
            icon: Icons.badge_outlined,
            title: 'Sin visitas registradas',
            message:
                'Autoriza una visita para que el conserje pueda recibirla.',
          )
        else
          ...state.misVisitas.map(
            (visita) => VisitaCard(
              visita: visita,
              onCancelar: visita.puedeCancelar
                  ? () => _cancelarVisita(visita)
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _accesos(BuildContext context, ControlAccesoState state) {
    final esperadas = state.visitasEsperadas
        .where((visita) => visita.estado.estaActiva)
        .toList(growable: false);

    return AppScrollView(
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Accesos',
                subtitle: 'Entradas, salidas y visitas del día.',
              ),
            ),
            if (_puedeRegistrar)
              FilledButton.icon(
                onPressed: state.procesando
                    ? null
                    : () => _registrarAcceso(state),
                icon: const Icon(Icons.login_rounded),
                label: const Text('Registrar entrada'),
              ),
          ],
        ),
        SectionHeader(
          title: 'Visitas esperadas',
          subtitle: '${esperadas.length} para hoy',
        ),
        if (esperadas.isEmpty)
          AppEmptyState(
            icon: Icons.event_available_outlined,
            title: 'Sin visitas esperadas',
            message: 'Las visitas autorizadas para hoy aparecerán aquí.',
            actionLabel: 'Actualizar',
            onAction: () => context.read<ControlAccesoBloc>().add(
              const ControlAccesoRefrescado(),
            ),
          )
        else
          ...esperadas.map((visita) => VisitaCard(visita: visita)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Bitácora',
                subtitle: 'Últimos movimientos registrados.',
              ),
            ),
            FilterChip(
              selected: state.soloAbiertos,
              label: const Text('Solo dentro'),
              onSelected: (valor) => context.read<ControlAccesoBloc>().add(
                BitacoraFiltroCambiado(
                  fecha: state.filtroFecha,
                  tipoPersona: state.filtroTipoPersona,
                  soloAbiertos: valor,
                ),
              ),
            ),
          ],
        ),
        if (state.accesos.isEmpty)
          const AppEmptyState(
            icon: Icons.login_outlined,
            title: 'Bitácora vacía',
            message: 'Aún no hay entradas registradas con estos filtros.',
          )
        else
          ...state.accesos.map(
            (acceso) => AccesoCard(
              acceso: acceso,
              onSalida: acceso.estaDentro && _puedeRegistrar
                  ? () => _registrarSalida(acceso)
                  : null,
            ),
          ),
      ],
    );
  }

  List<Visita> _filtrarVisitasPasadas(List<Visita> visitas) {
    final q = _busquedaPasadas.trim().toLowerCase();
    return visitas
        .where((visita) {
          if (_filtroEstadoPasadas != null &&
              visita.estado != _filtroEstadoPasadas) {
            return false;
          }
          if (q.isEmpty) return true;
          final fechaFormateada = formatearFecha(visita.fecha).toLowerCase();
          return visita.nombreVisitante.toLowerCase().contains(q) ||
              (visita.documento?.toLowerCase().contains(q) ?? false) ||
              visita.unidadIdentificador.toLowerCase().contains(q) ||
              (visita.usuarioNombre?.toLowerCase().contains(q) ?? false) ||
              (visita.patente?.toLowerCase().contains(q) ?? false) ||
              (visita.notas?.toLowerCase().contains(q) ?? false) ||
              visita.estado.etiqueta.toLowerCase().contains(q) ||
              fechaFormateada.contains(q);
        })
        .toList(growable: false);
  }

  Future<void> _exportarVisitasPasadasPdf(List<Visita> visitas) async {
    if (visitas.isEmpty) return;
    try {
      await ExportadorOperacionesPdfService.exportarVisitasPasadas(
        visitas: visitas,
        filtroBusqueda: _busquedaPasadas,
        filtroEstado: _filtroEstadoPasadas?.etiqueta,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo exportar el PDF: $e')));
    }
  }

  Widget _visitasPasadas(BuildContext context, ControlAccesoState state) {
    final filtradas = _filtrarVisitasPasadas(state.visitasPasadas);
    final estadosFiltro = <EstadoVisita?>[
      null,
      EstadoVisita.finalizada,
      EstadoVisita.vencida,
      EstadoVisita.cancelada,
    ];

    return AppScrollView(
      children: [
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: 'Visitas pasadas',
                subtitle:
                    '${filtradas.length} ${filtradas.length == 1 ? 'registro' : 'registros'} de visitas finalizadas, vencidas o canceladas.',
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: filtradas.isEmpty
                  ? null
                  : () => _exportarVisitasPasadasPdf(filtradas),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text('Exportar PDF'),
            ),
          ],
        ),
        TextField(
          controller: _busquedaPasadasController,
          decoration: InputDecoration(
            hintText: 'Buscar por visitante, documento, unidad, residente, patente o fecha',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _busquedaPasadas.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _busquedaPasadasController.clear();
                      setState(() => _busquedaPasadas = '');
                    },
                  )
                : null,
          ),
          onChanged: (valor) => setState(() => _busquedaPasadas = valor),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: estadosFiltro
              .map(
                (estado) => ChoiceChip(
                  selected: _filtroEstadoPasadas == estado,
                  label: Text(estado?.etiqueta ?? 'Todos los estados'),
                  onSelected: (_) =>
                      setState(() => _filtroEstadoPasadas = estado),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.md),
        if (filtradas.isEmpty)
          AppEmptyState(
            icon: Icons.history_rounded,
            title: state.visitasPasadas.isEmpty
                ? 'Sin visitas pasadas'
                : 'Sin coincidencias',
            message: state.visitasPasadas.isEmpty
                ? 'Las visitas finalizadas, vencidas o canceladas del proyecto aparecerán aquí.'
                : 'No hay visitas pasadas que coincidan con los filtros seleccionados.',
          )
        else
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < filtradas.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  OperacionVisitaTile(
                    visita: filtradas[i],
                    onAbrir: () => VisitaPasadaDetalleDialog.mostrar(
                      context,
                      filtradas[i],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _estacionamientos(ControlAccesoState state) {
    final visitas = state.estacionamientosVisita;
    if (visitas.isEmpty) {
      return const AppScrollView(
        children: [
          AppEmptyState(
            icon: Icons.local_parking_outlined,
            title: 'Sin estacionamientos de visita',
            message: 'El administrador debe crear estacionamientos con asignación de visita.',
          ),
        ],
      );
    }

    return AppScrollView(
      children: [
        SectionHeader(
          title: 'Estacionamientos de visita',
          subtitle: '${visitas.where((e) => e.disponible).length} disponibles',
        ),
        ...visitas.map(
          (estacionamiento) =>
              EstacionamientoCard(estacionamiento: estacionamiento),
        ),
      ],
    );
  }

  Widget _configuracion(BuildContext context, ControlAccesoState state) {
    return AppScrollView(
      children: [
        ConfiguracionControlAccesoForm(
          configuracion: state.configuracion,
          procesando: state.procesando,
          onGuardar: (horaLimite, minutosTolerancia) {
            context.read<ControlAccesoBloc>().add(
              ConfiguracionActualizarSolicitada(
                horaLimite: horaLimite,
                minutosTolerancia: minutosTolerancia,
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _crearVisita(ControlAccesoState state) async {
    final datos = await CrearVisitaDialog.mostrar(
      context,
      unidades: state.misUnidades,
    );
    if (!mounted || datos == null) return;

    context.read<ControlAccesoBloc>().add(
      VisitaCreadaSolicitada(
        unidadPrincipalId: datos.unidadPrincipalId,
        nombreVisitante: datos.nombreVisitante,
        documento: datos.documento,
        telefono: datos.telefono,
        cantidadPersonas: datos.cantidadPersonas,
        fecha: datos.fecha,
        horaDesde: datos.horaDesde,
        horaHasta: datos.horaHasta,
        requiereEstacionamiento: datos.requiereEstacionamiento,
        patente: datos.patente,
        notas: datos.notas,
      ),
    );
  }

  Future<void> _registrarAcceso(ControlAccesoState state) async {
    final datos = await RegistrarAccesoDialog.mostrar(
      context,
      unidades: state.unidades,
      visitasEsperadas: state.visitasEsperadas,
      estacionamientos: state.estacionamientos,
    );
    if (!mounted || datos == null) return;

    context.read<ControlAccesoBloc>().add(
      AccesoRegistrarSolicitado(
        tipoPersona: datos.tipoPersona,
        visitaId: datos.visitaId,
        unidadPrincipalId: datos.unidadPrincipalId,
        usuarioResidenteId: datos.usuarioResidenteId,
        nombre: datos.nombre,
        documento: datos.documento,
        patente: datos.patente,
        usarEstacionamiento: datos.usarEstacionamiento,
        estacionamientoId: datos.estacionamientoId,
        observaciones: datos.observaciones,
      ),
    );
  }

  Future<void> _registrarSalida(Acceso acceso) async {
    final cerrarVehiculo = await RegistrarSalidaDialog.mostrar(
      context,
      acceso: acceso,
    );
    if (!mounted || cerrarVehiculo == null) return;

    context.read<ControlAccesoBloc>().add(
      SalidaRegistrarSolicitada(id: acceso.id, cerrarVehiculo: cerrarVehiculo),
    );
  }

  Future<void> _cancelarVisita(Visita visita) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar visita'),
        content: Text('¿Cancelar la visita de ${visita.nombreVisitante}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancelar visita'),
          ),
        ],
      ),
    );
    if (!mounted || confirmado != true) return;

    context.read<ControlAccesoBloc>().add(VisitaCancelarSolicitada(visita.id));
  }
}
