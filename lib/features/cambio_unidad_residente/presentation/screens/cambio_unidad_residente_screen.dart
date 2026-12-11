import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_texto.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/buscador_unidad.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/widgets/admin_secciones.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../domain/entities/cambio_unidad_historial.dart';
import '../bloc/historial_cambio_unidad_bloc.dart';
import '../widgets/historial_cambio_unidad_view.dart';
import '../../domain/entities/ocupante_vinculado.dart';
import '../../domain/entities/residente_sin_unidad.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../bloc/cambio_unidad_residente_bloc.dart';

enum _FiltroHistorial { todas, movimientos, liberaciones, anexos }

class CambioUnidadResidenteScreen extends StatefulWidget {
  const CambioUnidadResidenteScreen({super.key});

  @override
  State<CambioUnidadResidenteScreen> createState() =>
      _CambioUnidadResidenteScreenState();
}

class _CambioUnidadResidenteScreenState
    extends State<CambioUnidadResidenteScreen> {
  final _busquedaController = TextEditingController();
  final _emailAnexoController = TextEditingController();
  String _busqueda = '';
  String _emailAnexo = '';
  _FiltroHistorial _filtroHistorial = _FiltroHistorial.todas;
  Timer? _emailDebounce;
  ResidenteSinUnidad? _residenteSeleccionado;
  String? _tipoAnexo;
  UnidadConOcupantes? _unidadSeleccionada;
  int _anexosCompletadosVistos = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CambioUnidadResidenteBloc>().add(
        const CambioUnidadIniciado(),
      );
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    _emailAnexoController.dispose();
    _emailDebounce?.cancel();
    super.dispose();
  }

  void _limpiarBusqueda() {
    _busquedaController.clear();
    setState(() => _busqueda = '');
  }

  void _limpiarFormularioAnexo() {
    _emailDebounce?.cancel();
    if (!mounted) return;

    setState(() {
      _emailAnexoController.clear();
      _emailAnexo = '';
      _residenteSeleccionado = null;
      _tipoAnexo = null;
      _unidadSeleccionada = null;
    });
  }

  void _onEmailAnexoCambiado(String valor) {
    setState(() {
      _emailAnexo = valor;

      if (_residenteSeleccionado != null &&
          valor.trim().toLowerCase() !=
              _residenteSeleccionado!.email.toLowerCase()) {
        _residenteSeleccionado = null;
      }
    });

    _emailDebounce?.cancel();

    final email = valor.trim();

    if (email.length < 3) {
      context.read<CambioUnidadResidenteBloc>().add(
        const ResidentesSinUnidadSolicitados(''),
      );
      return;
    }

    _emailDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<CambioUnidadResidenteBloc>().add(
        ResidentesSinUnidadSolicitados(email),
      );
    });
  }

  void _seleccionarResidente(ResidenteSinUnidad residente) {
    FocusScope.of(context).unfocus();

    setState(() {
      _residenteSeleccionado = residente;
      _emailAnexo = residente.email;
      _emailAnexoController.text = residente.email;
      _emailAnexoController.selection = TextSelection.collapsed(
        offset: residente.email.length,
      );
      _tipoAnexo = null;
      _unidadSeleccionada = null;
    });
  }

  bool _puedeAnexar(CambioUnidadResidenteState state) {
    return !state.procesando &&
        _residenteSeleccionado != null &&
        _tipoAnexo != null &&
        _unidadSeleccionada != null;
  }

  Future<void> _confirmarAnexo(ResidenteSinUnidad residente) async {
    final unidad = _unidadSeleccionada;
    final tipo = _tipoAnexo;

    if (unidad == null || tipo == null) return;

    final tipoLegible = tipo == 'propietario' ? 'Propietario' : 'Arrendatario';

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anexar residente'),
        content: Text(
          '¿Anexar a ${residente.nombre} (${residente.email}) a la unidad '
          '${unidad.etiqueta} como $tipoLegible?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Anexar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmado != true) return;

    context.read<CambioUnidadResidenteBloc>().add(
      AnexarResidenteSolicitado(
        usuarioId: residente.usuarioId,
        unidadPrincipalId: unidad.id,
        tipoVinculo: tipo,
      ),
    );
  }

  void _cambiarSeccion(SeccionCambioUnidad seccion) {
    final bloc = context.read<CambioUnidadResidenteBloc>();
    final state = bloc.state;
    if (state.seccion == seccion) return;

    setState(() {
      _busqueda = '';
      _busquedaController.clear();
    });

    bloc.add(SeccionCambioUnidadCambiada(seccion));

    if (seccion == SeccionCambioUnidad.historial && !state.historialCargado) {
      bloc.add(const HistorialCambiosSolicitado());
    }
  }

  void _notificaciones() {
    NotificacionesDialog.mostrar(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;

    if (auth is! AuthSuccess) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final usuario = auth.usuario;

    return BlocConsumer<CambioUnidadResidenteBloc, CambioUnidadResidenteState>(
      listenWhen: (anterior, actual) =>
          (actual.mensaje != null && actual.mensaje != anterior.mensaje) ||
          actual.anexosCompletados != anterior.anexosCompletados,
      listener: (context, state) {
        if (state.anexosCompletados > _anexosCompletadosVistos) {
          _anexosCompletadosVistos = state.anexosCompletados;
          _limpiarFormularioAnexo();
        }

        final mensaje = state.mensaje;
        if (mensaje == null) return;

        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(mensaje)));
        context.read<CambioUnidadResidenteBloc>().add(
          const MensajeCambioUnidadConsumido(),
        );
      },
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final esEscritorio = constraints.maxWidth >= 900;

            return AppShell(
              sections: seccionesAdmin(
                context,
                location: GoRouterState.of(context).matchedLocation,
                extras: _construirSecciones(state),
              ),
              userName: usuario.nombre,
              roleLabel: usuario.rol.name,
              onLogout: () =>
                  context.read<AuthBloc>().add(const LogoutRequested()),
              topBar: AppTopBar(
                greeting: 'Cambio de unidad de residente',
                avatarName: usuario.nombre,
                roleLabel: usuario.rol.name,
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
                    : () =>
                          context.read<AuthBloc>().add(const LogoutRequested()),
              ),
              body: _contenido(context, state),
            );
          },
        );
      },
    );
  }

  List<AppNavSection> _construirSecciones(CambioUnidadResidenteState state) {
    return [
      AppNavSection(
        title: 'Cambio de unidad',
        subtitle: 'Administración de residentes',
        items: [
          AppNavItem(
            label: 'Cambiar unidad',
            icon: Icons.swap_horiz_rounded,
            selected: state.seccion == SeccionCambioUnidad.mover,
            onTap: () => _cambiarSeccion(SeccionCambioUnidad.mover),
          ),
          AppNavItem(
            label: 'Liberar unidad',
            icon: Icons.meeting_room_outlined,
            selected: state.seccion == SeccionCambioUnidad.liberar,
            onTap: () => _cambiarSeccion(SeccionCambioUnidad.liberar),
          ),
          AppNavItem(
            label: 'Anexar residente',
            icon: Icons.person_add_alt_1_rounded,
            selected: state.seccion == SeccionCambioUnidad.anexar,
            onTap: () => _cambiarSeccion(SeccionCambioUnidad.anexar),
          ),
          AppNavItem(
            label: 'Historial de cambios',
            icon: Icons.history_rounded,
            selected: state.seccion == SeccionCambioUnidad.historial,
            onTap: () => _cambiarSeccion(SeccionCambioUnidad.historial),
          ),
          AppNavItem(
            label: 'Reportes PDF',
            icon: Icons.picture_as_pdf_outlined,
            selected: state.seccion == SeccionCambioUnidad.reportesPdf,
            onTap: () => _cambiarSeccion(SeccionCambioUnidad.reportesPdf),
          ),
        ],
      ),
    ];
  }

  Widget _contenido(BuildContext context, CambioUnidadResidenteState state) {
    if ((state.cargando ||
            state.status == CambioUnidadResidenteStatus.inicial) &&
        state.ocupantes.isEmpty &&
        state.unidades.isEmpty) {
      return const AppContent(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.tieneError && state.ocupantes.isEmpty && state.unidades.isEmpty) {
      return AppContent(
        child: AppScrollView(
          children: [
            AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'No se pudieron cargar los datos',
              message: state.mensaje ?? 'Intenta nuevamente.',
              actionLabel: 'Reintentar',
              onAction: () => context.read<CambioUnidadResidenteBloc>().add(
                const CambioUnidadRefrescado(),
              ),
            ),
          ],
        ),
      );
    }

    return AppContent(
      child: RefreshIndicator(
        onRefresh: () async {
          if (state.seccion == SeccionCambioUnidad.historial) {
            context.read<CambioUnidadResidenteBloc>().add(
              const HistorialCambiosSolicitado(),
            );
          } else if (state.seccion == SeccionCambioUnidad.reportesPdf) {
            context.read<HistorialCambioUnidadBloc>().add(
              const HistorialSolicitado(),
            );
          } else {
            context.read<CambioUnidadResidenteBloc>().add(
              const CambioUnidadRefrescado(),
            );
          }
        },
        child: AppScrollView(
          children: [
            SectionHeader(
              title: _tituloSeccion(state.seccion),
              subtitle: _subtituloSeccion(state.seccion),
              trailing: StatusPill(
                label: 'ADMINISTRACIÓN',
                color: context.palette.accent,
                compact: true,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (state.seccion == SeccionCambioUnidad.historial)
              _filtrosHistorial()
            else if (state.seccion != SeccionCambioUnidad.anexar &&
                state.seccion != SeccionCambioUnidad.reportesPdf) ...[
              AppFieldWidth(
                child: TextField(
                  controller: _busquedaController,
                  onChanged: (valor) => setState(() => _busqueda = valor),
                  decoration: InputDecoration(
                    hintText: state.seccion == SeccionCambioUnidad.mover
                        ? 'Buscar por nombre, RUT, correo o unidad...'
                        : 'Buscar unidad, agrupación u ocupante...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _busqueda.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            icon: const Icon(Icons.clear),
                            onPressed: _limpiarBusqueda,
                          ),
                  ),
                ),
              ),
            ],
            if (state.procesando) ...[
              const SizedBox(height: AppSpacing.md),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: AppSpacing.lg),
            switch (state.seccion) {
              SeccionCambioUnidad.mover => _vistaMover(context, state),
              SeccionCambioUnidad.liberar => _vistaLiberar(context, state),
              SeccionCambioUnidad.anexar => _vistaAnexar(context, state),
              SeccionCambioUnidad.historial => _vistaHistorial(context, state),
              SeccionCambioUnidad.reportesPdf =>
                const HistorialCambioUnidadView(),
            },
          ],
        ),
      ),
    );
  }

  String _tituloSeccion(SeccionCambioUnidad seccion) {
    return switch (seccion) {
      SeccionCambioUnidad.mover => 'Cambiar unidad',
      SeccionCambioUnidad.liberar => 'Liberar unidad',
      SeccionCambioUnidad.anexar => 'Anexar residente',
      SeccionCambioUnidad.historial => 'Historial de cambios',
      SeccionCambioUnidad.reportesPdf => 'Reportes PDF',
    };
  }

  String _subtituloSeccion(SeccionCambioUnidad seccion) {
    return switch (seccion) {
      SeccionCambioUnidad.mover =>
        'Mueve a un ocupante hacia una unidad sin ocupantes activos.',
      SeccionCambioUnidad.liberar =>
        'Desasocia a todos los ocupantes activos de una unidad.',
      SeccionCambioUnidad.anexar =>
        'Anexa residentes sin unidad a unidades vacías del proyecto.',
      SeccionCambioUnidad.historial =>
        'Movimientos, liberaciones y anexos realizados desde este módulo.',
      SeccionCambioUnidad.reportesPdf =>
        'Cada noche se guarda el PDF de los cambios del día anterior, y el '
            'día 1 el del mes anterior completo.',
    };
  }

  Widget _vistaMover(BuildContext context, CambioUnidadResidenteState state) {
    final filtrados = state.ocupantes
        .where((ocupante) => _coincideOcupante(ocupante, _busqueda))
        .toList(growable: false);

    if (state.ocupantes.isEmpty) {
      return const AppEmptyState(
        icon: Icons.groups_outlined,
        title: 'Sin ocupantes activos',
        message: 'No hay residentes con un vínculo de ocupación activo en este proyecto.',
      );
    }

    if (filtrados.isEmpty) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin coincidencias',
        message: 'No hay residentes que coincidan con la búsqueda.',
        actionLabel: 'Limpiar búsqueda',
        onAction: _limpiarBusqueda,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 1000 ? 2 : 1;
        final ancho =
            (constraints.maxWidth - (columnas - 1) * AppSpacing.md) / columnas;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final ocupante in filtrados)
              SizedBox(
                width: ancho,
                child: _OcupanteCard(
                  ocupante: ocupante,
                  onMover: () => _abrirMover(context, ocupante, state),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _vistaLiberar(BuildContext context, CambioUnidadResidenteState state) {
    final filtradas = state.unidadesConOcupantes
        .where((unidad) => _coincideUnidad(unidad, _busqueda))
        .toList(growable: false);

    if (state.unidadesConOcupantes.isEmpty) {
      return const AppEmptyState(
        icon: Icons.meeting_room_outlined,
        title: 'Sin unidades con ocupantes',
        message: 'Cuando una unidad tenga residentes activos podrás liberarla desde aquí.',
      );
    }

    if (filtradas.isEmpty) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin coincidencias',
        message: 'No hay unidades que coincidan con la búsqueda.',
        actionLabel: 'Limpiar búsqueda',
        onAction: _limpiarBusqueda,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 1100 ? 2 : 1;
        final ancho =
            (constraints.maxWidth - (columnas - 1) * AppSpacing.md) / columnas;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final unidad in filtradas)
              SizedBox(
                width: ancho,
                child: _UnidadLiberarCard(
                  unidad: unidad,
                  onLiberar: () => _abrirLiberar(context, unidad),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _vistaAnexar(
    BuildContext context,
    CambioUnidadResidenteState state,
  ) {
    final theme = Theme.of(context);
    final residente = _residenteSeleccionado;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Buscar residente sin unidad',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Escribe al menos 3 caracteres del correo y selecciona una '
          'sugerencia. Solo aparecen residentes sin unidad en ningún proyecto.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppFieldWidth(
          child: TextField(
            controller: _emailAnexoController,
            onChanged: _onEmailAnexoCambiado,
            decoration: InputDecoration(
              hintText: 'correo@ejemplo.cl',
              prefixIcon: const Icon(Icons.alternate_email_rounded),
              suffixIcon: _emailAnexoController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpiar',
                      icon: const Icon(Icons.clear),
                      onPressed: _limpiarFormularioAnexo,
                    ),
            ),
          ),
        ),
        if (residente == null) ...[
          const SizedBox(height: AppSpacing.sm),
          _sugerenciasAnexo(context, state),
        ],
        if (residente != null) ...[
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                AvatarBadge(name: residente.nombre, size: 46),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        residente.nombre.orPlaceholder('Residente'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${residente.email} · ${residente.rolLegible}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _limpiarFormularioAnexo,
                  child: const Text('Cambiar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '¿El residente es propietario o arrendatario?',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: const Text('Propietario'),
                selected: _tipoAnexo == 'propietario',
                onSelected: (_) => setState(() => _tipoAnexo = 'propietario'),
              ),
              ChoiceChip(
                label: const Text('Arrendatario'),
                selected: _tipoAnexo == 'arrendatario',
                onSelected: (_) => setState(() => _tipoAnexo = 'arrendatario'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Unidad vacía',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          BuscadorUnidad<UnidadConOcupantes>(
            items: state.unidadesVacias,
            seleccionado: _unidadSeleccionada,
            onSeleccionado: (unidad) =>
                setState(() => _unidadSeleccionada = unidad),
            etiqueta: (unidad) => unidad.etiqueta,
            textoBusqueda: (unidad) => unidad.textoBusqueda,
            label: 'Unidad',
            hint: 'Escribe la unidad o agrupación',
            emptyMessage: 'No hay unidades vacías que coincidan.',
            contadorSuffix: 'unidades vacías',
          ),
          if (state.unidadesVacias.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'No hay unidades vacías en este proyecto.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _puedeAnexar(state)
                  ? () => _confirmarAnexo(residente)
                  : null,
              icon: state.procesando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: Text(
                state.procesando ? 'Anexando...' : 'Anexar residente',
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sugerenciasAnexo(
    BuildContext context,
    CambioUnidadResidenteState state,
  ) {
    final theme = Theme.of(context);
    final email = _emailAnexo.trim();

    if (email.length < 3) {
      return Text(
        'Escribe al menos 3 caracteres para buscar por correo.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    if (state.cargandoResidentes) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: LinearProgressIndicator(),
      );
    }

    if (state.errorResidentes != null) {
      return Text(
        state.errorResidentes!,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      );
    }

    if (state.residentesSinUnidad.isEmpty) {
      return Text(
        'No hay residentes sin unidad con ese correo.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 260),
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final residente in state.residentesSinUnidad)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.person_outline_rounded),
                  title: Text(residente.email),
                  subtitle: Text(
                    '${residente.nombre} · ${residente.rolLegible}',
                  ),
                  onTap: () => _seleccionarResidente(residente),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filtrosHistorial() {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ChoiceChip(
          label: const Text('Todos'),
          selected: _filtroHistorial == _FiltroHistorial.todas,
          onSelected: (_) =>
              setState(() => _filtroHistorial = _FiltroHistorial.todas),
        ),
        ChoiceChip(
          label: const Text('Movimientos'),
          selected: _filtroHistorial == _FiltroHistorial.movimientos,
          onSelected: (_) =>
              setState(() => _filtroHistorial = _FiltroHistorial.movimientos),
        ),
        ChoiceChip(
          label: const Text('Liberaciones'),
          selected: _filtroHistorial == _FiltroHistorial.liberaciones,
          onSelected: (_) =>
              setState(() => _filtroHistorial = _FiltroHistorial.liberaciones),
        ),
        ChoiceChip(
          label: const Text('Anexos'),
          selected: _filtroHistorial == _FiltroHistorial.anexos,
          onSelected: (_) =>
              setState(() => _filtroHistorial = _FiltroHistorial.anexos),
        ),
      ],
    );
  }

  Widget _vistaHistorial(
    BuildContext context,
    CambioUnidadResidenteState state,
  ) {
    if (state.cargandoHistorial && state.historial.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.errorHistorial != null && state.historial.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'No se pudo cargar el historial',
        message: state.errorHistorial,
        actionLabel: 'Reintentar',
        onAction: () => context.read<CambioUnidadResidenteBloc>().add(
          const HistorialCambiosSolicitado(),
        ),
      );
    }

    if (state.historial.isEmpty) {
      return const AppEmptyState(
        icon: Icons.history_rounded,
        title: 'Sin cambios registrados',
        message: 'Los movimientos, liberaciones y anexos que realices aparecerán aquí.',
      );
    }

    final filtrados = state.historial
        .where((cambio) {
          return switch (_filtroHistorial) {
            _FiltroHistorial.todas => true,
            _FiltroHistorial.movimientos => cambio.tipo == 'mover',
            _FiltroHistorial.liberaciones => cambio.tipo == 'liberar',
            _FiltroHistorial.anexos => cambio.tipo == 'anexar',
          };
        })
        .toList(growable: false);

    if (filtrados.isEmpty) {
      return AppEmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'Sin resultados para este filtro',
        message: 'Prueba con otra categoría del historial.',
        actionLabel: 'Ver todos',
        onAction: () =>
            setState(() => _filtroHistorial = _FiltroHistorial.todas),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final cambio in filtrados) ...[
          _HistorialCambioCard(cambio: cambio),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Future<void> _abrirMover(
    BuildContext context,
    OcupanteVinculado ocupante,
    CambioUnidadResidenteState state,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final disponibles = state.unidadesDisponibles
        .where((unidad) => unidad.id != ocupante.unidadPrincipalId)
        .toList(growable: false);

    final destino = await showDialog<UnidadConOcupantes>(
      context: context,
      builder: (_) => _MoverResidenteDialog(
        ocupante: ocupante,
        unidadesDisponibles: disponibles,
      ),
    );

    if (!context.mounted || destino == null) return;

    context.read<CambioUnidadResidenteBloc>().add(
      ResidenteMovido(
        vinculoId: ocupante.vinculoId,
        unidadPrincipalId: destino.id,
      ),
    );
  }

  Future<void> _abrirLiberar(
    BuildContext context,
    UnidadConOcupantes unidad,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Liberar unidad'),
        content: Text(
          'Se quitarán ${unidad.ocupantes.length} ocupante(s) de la unidad '
          '${unidad.etiqueta}. Las cuentas y membresías al proyecto no se '
          'eliminarán, y el historial se conservará. ¿Continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: const Text('Liberar unidad'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmado != true) return;

    context.read<CambioUnidadResidenteBloc>().add(UnidadLiberada(unidad.id));
  }

  bool _coincideOcupante(OcupanteVinculado ocupante, String busqueda) {
    final terminos = _terminos(busqueda);
    if (terminos.isEmpty) return true;

    final texto = [
      ocupante.usuarioNombre,
      ocupante.usuarioRut ?? '',
      ocupante.usuarioEmail ?? '',
      ocupante.unidad,
      ocupante.agrupacion ?? '',
      ocupante.tipoLegible,
    ].join(' ').toLowerCase();

    return terminos.every(texto.contains);
  }

  bool _coincideUnidad(UnidadConOcupantes unidad, String busqueda) {
    final terminos = _terminos(busqueda);
    if (terminos.isEmpty) return true;

    final texto = unidad.textoBusqueda.toLowerCase();
    return terminos.every(texto.contains);
  }

  List<String> _terminos(String busqueda) {
    return busqueda
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .where((termino) => termino.isNotEmpty)
        .toList(growable: false);
  }
}

class _OcupanteCard extends StatelessWidget {
  const _OcupanteCard({required this.ocupante, required this.onMover});

  final OcupanteVinculado ocupante;
  final VoidCallback onMover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rut = ocupante.usuarioRut.orPlaceholder('');
    final correo = ocupante.usuarioEmail.orPlaceholder('');
    final contacto = [
      if (rut.isNotEmpty) 'RUT $rut',
      if (correo.isNotEmpty) correo,
    ].join(' · ');

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AvatarBadge(name: ocupante.usuarioNombre, size: 46),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ocupante.usuarioNombre.orPlaceholder('Residente'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      contacto.isEmpty ? 'Sin datos de contacto' : contacto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.apartment_rounded,
                size: 16,
                color: context.palette.inkMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  ocupante.etiqueta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusPill(
                label: ocupante.tipoLegible,
                color: context.palette.accent,
                icon: Icons.badge_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: onMover,
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: const Text('Mover de unidad'),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnidadLiberarCard extends StatelessWidget {
  const _UnidadLiberarCard({required this.unidad, required this.onLiberar});

  final UnidadConOcupantes unidad;
  final VoidCallback onLiberar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final propietario = unidad.propietario;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.meeting_room_outlined,
                size: 30,
                color: context.palette.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      unidad.etiqueta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (propietario != null)
                      Text(
                        'Propietario: '
                        '${propietario.usuarioNombre.orPlaceholder('Propietario')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              StatusPill(
                label: '${unidad.ocupantes.length} ocupante(s)',
                color: context.palette.accent,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final ocupante in unidad.ocupantes)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 18,
                    color: context.palette.inkMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      ocupante.usuarioNombre.orPlaceholder('Residente'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  StatusPill(
                    label: ocupante.tipoLegible,
                    color: context.palette.primary,
                    compact: true,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: onLiberar,
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(
                  color: theme.colorScheme.error.withValues(alpha: 0.45),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Liberar unidad'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistorialCambioCard extends StatefulWidget {
  const _HistorialCambioCard({required this.cambio});

  final CambioUnidadHistorial cambio;

  @override
  State<_HistorialCambioCard> createState() => _HistorialCambioCardState();
}

class _HistorialCambioCardState extends State<_HistorialCambioCard> {
  bool _expandido = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final esMovimiento = widget.cambio.tipo == 'mover';
    final esAnexo = widget.cambio.tipo == 'anexar';
    final color = esAnexo
        ? p.success
        : esMovimiento
        ? p.primary
        : p.accent;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Icon(
                  esAnexo
                      ? Icons.person_add_alt_1_rounded
                      : esMovimiento
                      ? Icons.swap_horiz_rounded
                      : Icons.logout_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.cambio.resumen,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${widget.cambio.usuario ?? 'Sistema'} · '
                      '${_fechaHora(widget.cambio.creadoEn)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusPill(
                label: esAnexo
                    ? 'Anexo'
                    : esMovimiento
                    ? 'Movimiento'
                    : 'Liberación',
                color: color,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _expandido = !_expandido),
              icon: Icon(
                _expandido
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
              ),
              label: Text(_expandido ? 'Ocultar detalle' : 'Ver detalle'),
            ),
          ),
          if (_expandido) ...[const Divider(), ..._detalle(context)],
        ],
      ),
    );
  }

  List<Widget> _detalle(BuildContext context) {
    final datos = widget.cambio.datos;

    if (widget.cambio.tipo == 'anexar') {
      final residente = _mapa(datos['residente']);
      final unidad = _mapa(datos['unidad']);

      return [
        _fila('Residente', _texto(residente['nombre'], 'Residente')),
        _fila('RUT', _texto(residente['rut'], '-')),
        _fila('Vínculo', _tipoLegible(_texto(residente['tipo_vinculo'], ''))),
        _fila('Unidad', _etiquetaUnidad(unidad)),
      ];
    }

    if (widget.cambio.tipo == 'liberar') {
      final unidad = _mapa(datos['unidad']);
      final ocupantes = datos['ocupantes'] is List
          ? (datos['ocupantes'] as List).whereType<Map>()
          : const <Map>[];

      return [
        _fila('Unidad', _etiquetaUnidad(unidad)),
        _fila('Ocupantes', '${ocupantes.length}'),
        for (final ocupante in ocupantes)
          _fila(
            'Residente',
            '${_texto(_mapa(ocupante)['nombre'], 'Residente')} · '
                '${_tipoLegible(_texto(_mapa(ocupante)['tipo_vinculo'], ''))}',
          ),
      ];
    }

    final residente = _mapa(datos['residente']);
    final origen = _mapa(datos['origen']);
    final destino = _mapa(datos['destino']);

    return [
      _fila('Residente', _texto(residente['nombre'], 'Residente')),
      _fila('RUT', _texto(residente['rut'], '-')),
      _fila('Vínculo', _tipoLegible(_texto(residente['tipo_vinculo'], ''))),
      _fila('Origen', _etiquetaUnidad(origen)),
      _fila('Destino', _etiquetaUnidad(destino)),
      ..._filasReasignaciones(datos),
    ];
  }

  List<Widget> _filasReasignaciones(Map<String, dynamic> datos) {
    final reasignaciones = _mapa(datos['reasignaciones']);
    final reservas = _int(_mapa(reasignaciones['reservas'])['cantidad']);
    final paquetes = _int(_mapa(reasignaciones['paquetes'])['cantidad']);

    return [
      if (reservas > 0) _fila('Reservas futuras', 'Reasignadas: $reservas'),
      if (paquetes > 0) _fila('Paquetes pendientes', 'Reasignados: $paquetes'),
    ];
  }

  int _int(Object? valor) {
    if (valor is int) return valor;
    return int.tryParse(valor?.toString() ?? '') ?? 0;
  }

  Widget _fila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              etiqueta,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.palette.inkMuted),
            ),
          ),
          Expanded(
            child: Text(valor, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  String _fechaHora(DateTime? fecha) {
    if (fecha == null) return 'Sin fecha';

    final local = fecha.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    final hora = local.hour.toString().padLeft(2, '0');
    final minuto = local.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year} $hora:$minuto';
  }

  Map<String, dynamic> _mapa(Object? valor) {
    return valor is Map ? Map<String, dynamic>.from(valor) : const {};
  }

  String _texto(Object? valor, String marcador) {
    final texto = valor?.toString().trim() ?? '';
    return texto.isEmpty || texto.toLowerCase() == 'null' ? marcador : texto;
  }

  String _etiquetaUnidad(Map<String, dynamic> unidad) {
    final partes = <String>[
      _texto(unidad['agrupacion'], ''),
      _texto(unidad['identificador'], ''),
    ].where((parte) => parte.isNotEmpty).toList(growable: false);

    return partes.isEmpty ? 'Unidad sin identificar' : partes.join(' · ');
  }

  String _tipoLegible(String tipo) {
    return switch (tipo) {
      'propietario' => 'Propietario',
      'arrendatario' => 'Arrendatario',
      'residente' => 'Residente',
      'familiar' => 'Familiar',
      _ => tipo.isEmpty ? '-' : tipo,
    };
  }
}

class _MoverResidenteDialog extends StatefulWidget {
  const _MoverResidenteDialog({
    required this.ocupante,
    required this.unidadesDisponibles,
  });

  final OcupanteVinculado ocupante;
  final List<UnidadConOcupantes> unidadesDisponibles;

  @override
  State<_MoverResidenteDialog> createState() => _MoverResidenteDialogState();
}

class _MoverResidenteDialogState extends State<_MoverResidenteDialog> {
  UnidadConOcupantes? _destino;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Mover a ${widget.ocupante.usuarioNombre}'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Unidad actual: ${widget.ocupante.etiqueta}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (widget.unidadesDisponibles.isEmpty)
                Text(
                  'No hay unidades disponibles sin ocupantes activos.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                )
              else ...[
                BuscadorUnidad<UnidadConOcupantes>(
                  items: widget.unidadesDisponibles,
                  seleccionado: _destino,
                  onSeleccionado: (unidad) => setState(() => _destino = unidad),
                  etiqueta: (unidad) => unidad.etiqueta,
                  textoBusqueda: (unidad) => unidad.textoBusqueda,
                  subtitulo: (unidad) => unidad.propietario == null
                      ? 'Sin propietario activo'
                      : 'Propietario: ${unidad.propietario!.usuarioNombre}',
                  label: 'Unidad de destino',
                  hint: 'Toca para ver las unidades disponibles',
                  contadorSuffix: 'unidades disponibles',
                  emptyMessage: 'Sin unidades disponibles',
                  loadingMessage: 'Cargando unidades...',
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Al mover, se cerrará el vínculo actual y se creará uno '
                  'nuevo en la unidad de destino. El historial se conserva. '
                  'Las reservas futuras y los paquetes pendientes del residente '
                  'se transferirán automáticamente a la nueva unidad.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _destino == null
              ? null
              : () => Navigator.of(context).pop(_destino),
          child: const Text('Mover'),
        ),
      ],
    );
  }
}
