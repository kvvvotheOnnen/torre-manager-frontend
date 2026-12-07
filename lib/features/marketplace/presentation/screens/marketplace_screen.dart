import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/funcion_rutas.dart';
import '../../../../core/services/exportador_operaciones_pdf_service.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/domain/entities/funcion_dashboard.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/admin_secciones.dart';
import '../../../dashboard/presentation/widgets/icono_funcion.dart';
import '../../domain/entities/categoria_producto.dart';
import '../../domain/entities/publicacion_marketplace.dart';
import '../bloc/marketplace_bloc.dart';
import '../widgets/eliminar_publicacion_dialog.dart';
import '../widgets/operacion_publicacion_tile.dart';
import '../widgets/opciones_publicacion_dialog.dart';
import '../widgets/publicacion_card.dart';
import '../widgets/publicacion_detalle_dialog.dart';
import '../widgets/publicacion_form_dialog.dart';
import '../widgets/rechazar_solicitud_dialog.dart';

const _altoContenidoTarjeta = 225.0;

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _busqueda = TextEditingController();
  bool _adminDetectado = false;
  bool _contadorSolicitado = false;

  @override
  void initState() {
    super.initState();

    final funciones = context.read<FuncionesDashboardBloc>();
    funciones.add(const FuncionesSolicitadas());

    final admin = _esAdmin(funciones.state);
    _adminDetectado = admin;
    context.read<MarketplaceBloc>().add(const MarketplaceSolicitadas());
    _solicitarContadorSolicitudes();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  FuncionDashboard? _funcion(FuncionesDashboardState state) {
    for (final funcion in state.funciones) {
      if (funcion.id == 'marketplace' ||
          funcion.ruta == AppRoutes.marketplace) {
        return funcion;
      }
    }
    return null;
  }

  bool _esAdmin(FuncionesDashboardState state) {
    return _funcion(state)?.puede('gestionar') ?? false;
  }

  bool _puede(String accion) {
    final state = context.read<FuncionesDashboardBloc>().state;
    return _funcion(state)?.puede(accion) ?? false;
  }

  void _solicitarContadorSolicitudes() {
    if (_contadorSolicitado || !_puede('aprobar')) {
      return;
    }

    _contadorSolicitado = true;
    context.read<MarketplaceBloc>().add(const ContadorSolicitudesSolicitado());
  }

  Future<void> _abrirFormulario([PublicacionMarketplace? publicacion]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final datos = await PublicacionFormDialog.mostrar(
      context,
      publicacion: publicacion,
    );

    if (!mounted || datos == null) {
      return;
    }

    context.read<MarketplaceBloc>().add(
      PublicacionGuardada(
        id: datos.id,
        titulo: datos.titulo,
        descripcion: datos.descripcion,
        precio: datos.precio,
        categoria: datos.categoria,
        condicion: datos.condicion,
        foto: datos.foto,
      ),
    );
  }

  Future<void> _abrirDetalle(PublicacionMarketplace publicacion) {
    FocusManager.instance.primaryFocus?.unfocus();
    final puedeFavoritos = _puede('favoritos');
    final procesando =
        context.read<MarketplaceBloc>().state.procesandoId == publicacion.id;

    return PublicacionDetalleDialog.mostrar(
      context,
      publicacion,
      onEditar: publicacion.puedeEditar && !procesando
          ? () => _abrirFormulario(publicacion)
          : null,
      onEliminar: publicacion.puedeEliminar && !procesando
          ? () => _gestionarEliminacion(publicacion)
          : null,
      onFavorito: puedeFavoritos && !publicacion.esMia && !procesando
          ? () => _alternarFavorito(publicacion)
          : null,
    );
  }

  Future<void> _gestionarEliminacion(PublicacionMarketplace publicacion) async {
    if (publicacion.esMia && publicacion.estaDisponible) {
      final accion = await OpcionesPublicacionDialog.mostrar(context);
      if (!mounted || accion == null) {
        return;
      }

      final bloc = context.read<MarketplaceBloc>();
      switch (accion) {
        case AccionPropietario.retirar:
          bloc.add(PublicacionRetiradaSolicitada(publicacion.id));
        case AccionPropietario.vender:
          bloc.add(PublicacionVendidaSolicitada(publicacion.id));
      }
      return;
    }

    final motivo = await EliminarPublicacionDialog.mostrar(
      context,
      publicacion,
    );
    if (!mounted || motivo == null) {
      return;
    }

    context.read<MarketplaceBloc>().add(
      PublicacionEliminadaSolicitada(id: publicacion.id, motivo: motivo),
    );
  }

  void _alternarFavorito(PublicacionMarketplace publicacion) {
    context.read<MarketplaceBloc>().add(
      FavoritoMarketplaceAlternado(
        id: publicacion.id,
        favorito: !publicacion.esFavorita,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<FuncionesDashboardBloc>();
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;
    final location = GoRouterState.of(context).matchedLocation;
    final sections = usuario?.rol == Rol.administrador
        ? seccionesAdmin(context, location: location)
        : _construirSecciones(location, funciones);

    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;
        return AppShell(
          sections: sections,
          userName: usuario?.nombre ?? '',
          roleLabel: usuario?.rol.name ?? '',
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: 'Marketplace',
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
                anterior.funciones != actual.funciones,
            listener: (context, state) {
              final admin = _esAdmin(state);
              if (admin && !_adminDetectado) {
                _adminDetectado = true;
                context.read<MarketplaceBloc>().add(
                  const MarketplaceSolicitadas(),
                );
              }
              _solicitarContadorSolicitudes();
            },
            child: BlocConsumer<MarketplaceBloc, MarketplaceState>(
              listenWhen: (anterior, actual) =>
                  actual.mensaje != null && actual.mensaje != anterior.mensaje,
              listener: (context, state) {
                final mensaje = state.mensaje;
                if (mensaje == null) {
                  return;
                }

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(mensaje)));
                context.read<MarketplaceBloc>().add(
                  const MensajeMarketplaceConsumido(),
                );
              },
              builder: (context, state) {
                final puedePublicar = _puede('publicar');
                final puedeFavoritos = _puede('favoritos');
                final puedeGestionar = _puede('gestionar');
                final puedeAprobar = _puede('aprobar');

                return AppContent(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<MarketplaceBloc>().add(
                        const MarketplaceSolicitadas(),
                      );
                    },
                    child: AppScrollView(
                      children: [
                        SectionHeader(
                          title: 'Marketplace',
                          subtitle: 'Compra y venta entre vecinos del recinto',
                          trailing: state.vista == MarketplaceVista.operaciones
                              ? FilledButton.tonalIcon(
                                  onPressed: state.publicacionesVisibles.isEmpty
                                      ? null
                                      : () => _exportarOperacionesPdf(state),
                                  icon: const Icon(
                                    Icons.picture_as_pdf_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Exportar PDF'),
                                )
                              : puedePublicar
                              ? FilledButton.icon(
                                  onPressed: state.ocupado
                                      ? null
                                      : _abrirFormulario,
                                  icon: state.ocupado
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.add_rounded),
                                  label: Text(
                                    state.ocupado ? 'Procesando…' : 'Publicar',
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppFieldWidth(
                                child: TextField(
                                  controller: _busqueda,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                    ),
                                    hintText:
                                        'Buscar por nombre, estado o fecha',
                                    suffixIcon: state.busqueda.isEmpty
                                        ? null
                                        : IconButton(
                                            tooltip: 'Limpiar búsqueda',
                                            onPressed: () {
                                              _busqueda.clear();
                                              context.read<MarketplaceBloc>().add(
                                                const BusquedaMarketplaceCambiada(
                                                  '',
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.clear_rounded,
                                            ),
                                          ),
                                  ),
                                  onChanged: (texto) => context
                                      .read<MarketplaceBloc>()
                                      .add(BusquedaMarketplaceCambiada(texto)),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  if (puedeGestionar) ...[
                                    _BotonVista(
                                      icono: Icons.visibility_outlined,
                                      etiqueta: 'Disponibles',
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.catalogo,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.catalogo,
                                              todas: false,
                                            ),
                                          ),
                                    ),
                                    _BotonVista(
                                      icono: Icons.receipt_long_outlined,
                                      etiqueta: 'Operaciones',
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.operaciones,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.operaciones,
                                            ),
                                          ),
                                    ),
                                  ],
                                  if (puedeAprobar)
                                    _BotonVista(
                                      icono: Icons.inbox_outlined,
                                      etiqueta: 'Solicitudes',
                                      contador: state.pendientes,
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.solicitudes,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.solicitudes,
                                            ),
                                          ),
                                    ),
                                  if (!puedeGestionar)
                                    _BotonVista(
                                      icono: Icons.grid_view_outlined,
                                      etiqueta: 'Catálogo',
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.catalogo,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.catalogo,
                                            ),
                                          ),
                                    ),
                                  if (puedePublicar)
                                    _BotonVista(
                                      icono: Icons.inventory_2_outlined,
                                      etiqueta: 'Mis publicaciones',
                                      activo:
                                          state.vista == MarketplaceVista.mias,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.mias,
                                            ),
                                          ),
                                    ),
                                  if (puedeFavoritos)
                                    _BotonVista(
                                      icono: Icons.favorite_border,
                                      etiqueta: 'Mis favoritos',
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.favoritos,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.favoritos,
                                            ),
                                          ),
                                    ),
                                  if (puedePublicar)
                                    _BotonVista(
                                      icono: Icons.history,
                                      etiqueta: 'Historial',
                                      activo:
                                          state.vista ==
                                          MarketplaceVista.historial,
                                      onPressed: () =>
                                          context.read<MarketplaceBloc>().add(
                                            const VistaMarketplaceCambiada(
                                              MarketplaceVista.historial,
                                            ),
                                          ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  ChoiceChip(
                                    label: const Text('Todas las categorías'),
                                    selected: state.categoria == null,
                                    onSelected: (_) =>
                                        context.read<MarketplaceBloc>().add(
                                          const FiltroCategoriaCambiado(null),
                                        ),
                                  ),
                                  for (final categoria
                                      in CategoriaProducto.values)
                                    ChoiceChip(
                                      label: Text(categoria.etiqueta),
                                      selected: state.categoria == categoria,
                                      onSelected: (_) =>
                                          context.read<MarketplaceBloc>().add(
                                            FiltroCategoriaCambiado(categoria),
                                          ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (state.cargando)
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xxl,
                            ),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.tieneError)
                          AppEmptyState(
                            icon: Icons.cloud_off_outlined,
                            title: 'No se pudo cargar el marketplace',
                            message: state.mensaje ?? 'Intenta nuevamente.',
                            actionLabel: 'Reintentar',
                            onAction: () => context.read<MarketplaceBloc>().add(
                              const MarketplaceSolicitadas(),
                            ),
                          )
                        else if (state.sinResultados)
                          AppEmptyState(
                            icon: switch (state.vista) {
                              MarketplaceVista.operaciones =>
                                Icons.receipt_long_outlined,
                              MarketplaceVista.solicitudes =>
                                Icons.inbox_outlined,
                              _ => Icons.storefront_outlined,
                            },
                            title: switch (state.vista) {
                              MarketplaceVista.operaciones => 'Sin operaciones',
                              MarketplaceVista.solicitudes => 'Sin solicitudes',
                              _ => 'Sin publicaciones',
                            },
                            message: switch (state.vista) {
                              MarketplaceVista.operaciones => 'Las publicaciones vendidas, retiradas o eliminadas aparecerán aquí.',
                              MarketplaceVista.solicitudes => 'No hay publicaciones pendientes de aprobación.',
                              _ =>
                                'No hay artículos que coincidan con el filtro.',
                            },
                            actionLabel: 'Limpiar filtros',
                            onAction: () {
                              _busqueda.clear();
                              final bloc = context.read<MarketplaceBloc>();
                              bloc
                                ..add(const BusquedaMarketplaceCambiada(''))
                                ..add(const FiltroCategoriaCambiado(null));
                            },
                          )
                        else if (state.vista == MarketplaceVista.operaciones)
                          _listaOperaciones(state)
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columnas = constraints.maxWidth >= 1050
                                  ? 3
                                  : constraints.maxWidth >= 680
                                  ? 2
                                  : 1;
                              final ancho =
                                  (constraints.maxWidth -
                                      (columnas - 1) * AppSpacing.md) /
                                  columnas;
                              final altoTarjeta =
                                  ancho * 3 / 4 + _altoContenidoTarjeta;

                              return Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                children: [
                                  for (final publicacion
                                      in state.publicacionesVisibles)
                                    SizedBox(
                                      width: ancho,
                                      height: altoTarjeta,
                                      child: PublicacionCard(
                                        publicacion: publicacion,
                                        procesando:
                                            state.procesandoId ==
                                            publicacion.id,
                                        onAbrir: () =>
                                            _abrirDetalle(publicacion),
                                        onEditar: publicacion.puedeEditar
                                            ? () =>
                                                  _abrirFormulario(publicacion)
                                            : null,
                                        onEliminar: publicacion.puedeEliminar
                                            ? () => _gestionarEliminacion(
                                                publicacion,
                                              )
                                            : null,
                                        onFavorito:
                                            puedeFavoritos && !publicacion.esMia
                                            ? () =>
                                                  _alternarFavorito(publicacion)
                                            : null,
                                        onAprobar:
                                            puedeAprobar &&
                                                state.vista ==
                                                    MarketplaceVista.solicitudes
                                            ? () => context
                                                  .read<MarketplaceBloc>()
                                                  .add(
                                                    SolicitudAprobadaSolicitada(
                                                      publicacion.id,
                                                    ),
                                                  )
                                            : null,
                                        onRechazar:
                                            puedeAprobar &&
                                                state.vista ==
                                                    MarketplaceVista.solicitudes
                                            ? () =>
                                                  _gestionarRechazo(publicacion)
                                            : null,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _listaOperaciones(MarketplaceState state) {
    final publicaciones = state.publicacionesVisibles;

    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < publicaciones.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            OperacionPublicacionTile(
              publicacion: publicaciones[i],
              onAbrir: () => _abrirDetalle(publicaciones[i]),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _exportarOperacionesPdf(MarketplaceState state) async {
    final publicaciones = state.publicacionesVisibles;
    if (publicaciones.isEmpty) return;
    try {
      await ExportadorOperacionesPdfService.exportarOperacionesMarketplace(
        publicaciones: publicaciones,
        filtroBusqueda: state.busqueda,
        filtroCategoria: state.categoria?.etiqueta,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo exportar el PDF: $e')));
    }
  }

  Future<void> _gestionarRechazo(PublicacionMarketplace publicacion) async {
    final motivo = await RechazarSolicitudDialog.mostrar(context, publicacion);

    if (motivo == null || motivo.trim().isEmpty || !mounted) {
      return;
    }

    context.read<MarketplaceBloc>().add(
      SolicitudRechazadaSolicitada(id: publicacion.id, motivo: motivo.trim()),
    );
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
