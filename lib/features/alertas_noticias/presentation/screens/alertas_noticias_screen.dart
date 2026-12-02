import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../domain/entities/comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';
import '../bloc/comunicados_bloc.dart';
import '../widgets/comunicado_card.dart';
import '../widgets/comunicado_formulario.dart';
import '../widgets/comunicado_historial_card.dart';

class AlertasNoticiasScreen extends StatefulWidget {
  const AlertasNoticiasScreen({super.key});

  @override
  State<AlertasNoticiasScreen> createState() => _AlertasNoticiasScreenState();
}

class _AlertasNoticiasScreenState extends State<AlertasNoticiasScreen> {
  final _formularioKey = GlobalKey<ComunicadoFormularioState>();

  bool _esGestor = false;
  bool _habilitado = false;
  bool _capacidadesListas = false;
  String _firmaCapacidades = '';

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

    final habilitado = _resolverHabilitado(state);
    final gestor = habilitado && _resolverGestor(state);
    final firma = '$habilitado|$gestor';

    if (_capacidadesListas && firma == _firmaCapacidades) return;

    setState(() {
      _habilitado = habilitado;
      _esGestor = gestor;
      _capacidadesListas = true;
      _firmaCapacidades = firma;
    });

    if (!habilitado) return;

    context.read<ComunicadosBloc>().add(
      ComunicadosSolicitados(esGestor: gestor),
    );
  }

  bool _resolverHabilitado(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) return true;

    return state.funciones.any(
      (funcion) =>
          funcion.id == 'alertas_noticias' ||
          funcion.ruta == AppRoutes.alertasNoticias,
    );
  }

  bool _resolverGestor(FuncionesDashboardState state) {
    if (state.status == FuncionesDashboardStatus.error) {
      final rol = _rol();
      return rol == Rol.superadmin || rol == Rol.administrador;
    }

    return state.funciones.any(
      (funcion) =>
          (funcion.id == 'alertas_noticias' ||
              funcion.ruta == AppRoutes.alertasNoticias) &&
          funcion.puede('publicar'),
    );
  }

  void _mostrarMensaje(BuildContext context, ComunicadosState state) {
    final mensaje = state.mensaje;
    if (mensaje == null) return;

    if (mensaje.startsWith('Alerta publicada') ||
        mensaje.startsWith('Noticia publicada')) {
      _formularioKey.currentState?.limpiar();
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));

    context.read<ComunicadosBloc>().add(
      const MensajeComunicadosConsumido(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthSuccess) return const SizedBox.shrink();
        final usuario = authState.usuario;

        return BlocConsumer<FuncionesDashboardBloc, FuncionesDashboardState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.funciones != current.funciones,
          listener: (context, state) => _sincronizar(state),
          builder: (context, funcionesState) {
            return BlocConsumer<ComunicadosBloc, ComunicadosState>(
              listenWhen: (previous, current) =>
                  current.mensaje != null &&
                  current.mensaje != previous.mensaje,
              listener: _mostrarMensaje,
              builder: (context, state) {
                return ShellFunciones(
                  usuario: usuario,
                  funciones: funcionesState.funciones,
                  location: AppRoutes.alertasNoticias,
                  titulo: 'Alertas y noticias',
                  body: _contenido(context, state),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _contenido(BuildContext context, ComunicadosState state) {
    if (!_capacidadesListas) {
      return const _CargandoComunicados();
    }

    if (!_habilitado) {
      return AppContent(
        child: AppScrollView(
          children: const [
            AppEmptyState(
              icon: Icons.campaign_outlined,
              title: 'Módulo no disponible',
              message:
                  'El módulo de alertas y noticias no está habilitado para '
                  'este proyecto.',
            ),
          ],
        ),
      );
    }

    if (state.tieneError &&
        state.alertas.isEmpty &&
        state.noticias.isEmpty &&
        state.historial.isEmpty) {
      return AppContent(
        child: AppScrollView(
          children: [
            AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'No se pudieron cargar los comunicados',
              message: state.mensaje ?? 'Intenta nuevamente.',
              actionLabel: 'Reintentar',
              onAction: () => context.read<ComunicadosBloc>().add(
                const ComunicadosRefrescadas(),
              ),
            ),
          ],
        ),
      );
    }

    return AppContent(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<ComunicadosBloc>().add(
            const ComunicadosRefrescadas(),
          );
        },
        child: AppScrollView(
          children: [
            if (_esGestor) ...[
              _SelectorVista(
                vista: state.vista,
                pendientes: state.historialPendiente.length,
                onCambiar: (vista) => context.read<ComunicadosBloc>().add(
                  VistaComunicadosCambiada(vista),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (_esGestor && state.vista == VistaComunicados.gestion)
              _vistaGestion(context, state)
            else
              _vistaTablero(context, state),
          ],
        ),
      ),
    );
  }

  Widget _vistaTablero(BuildContext context, ComunicadosState state) {
    final alertas = state.alertasVisibles;
    final noticias = state.noticiasFiltradas;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (alertas.isNotEmpty) ...[
          const SectionHeader(
            title: 'Alertas activas',
            subtitle: 'Avisos importantes que requieren tu atención.',
          ),
          const SizedBox(height: AppSpacing.md),
          ...alertas.map(
            (alerta) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ComunicadoCard(
                comunicado: alerta,
                onOcultar: () => context.read<ComunicadosBloc>().add(
                  AlertaComunicadoOcultada(alerta.id),
                ),
                onVerAdjunto: () => _abrirAdjunto(alerta.archivoUrl),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SectionHeader(
          title: 'Noticias y comunicados',
          subtitle: 'Información permanente del condominio.',
        ),
        const SizedBox(height: AppSpacing.md),
        _FiltrosCategoria(
          seleccionada: state.categoria,
          onSeleccionar: (categoria) => context.read<ComunicadosBloc>().add(
            CategoriaComunicadosCambiada(categoria),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (state.cargando && state.noticias.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (noticias.isEmpty)
          const AppEmptyState(
            icon: Icons.article_outlined,
            title: 'Sin noticias por ahora',
            message: 'No hay comunicados para la categoría seleccionada.',
          )
        else
          ...noticias.map(
            (noticia) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ComunicadoCard(
                comunicado: noticia,
                onVerAdjunto: () => _abrirAdjunto(noticia.archivoUrl),
                mostrarMetricas: _esGestor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _vistaGestion(BuildContext context, ComunicadosState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ComunicadoFormulario(
          key: _formularioKey,
          creando: state.creando,
          onPublicar: (datos) => context.read<ComunicadosBloc>().add(
            ComunicadoCreadoSolicitado(
              tipo: datos.tipo,
              titulo: datos.titulo,
              mensaje: datos.mensaje,
              categoria: datos.categoria,
              destinatarios: datos.destinatarios,
              adjunto: datos.adjunto,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(
          title: 'Historial y control de lecturas',
          subtitle: 'Estado y alcance de las publicaciones del recinto.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (state.historial.isEmpty)
          const AppEmptyState(
            icon: Icons.history_outlined,
            title: 'Sin publicaciones todavía',
            message: 'Las alertas y noticias que publiques aparecerán aquí.',
          )
        else
          ...state.historial.map(
            (comunicado) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ComunicadoHistorialCard(
                comunicado: comunicado,
                procesando: state.procesandoId == comunicado.id,
                onVerAdjunto: () => _abrirAdjunto(comunicado.archivoUrl),
                onResolver: comunicado.puedeResolver
                    ? () => context.read<ComunicadosBloc>().add(
                        ComunicadoResolverSolicitado(comunicado.id),
                      )
                    : null,
                onEliminar: comunicado.puedeEliminar
                    ? () => _confirmarEliminacion(context, comunicado)
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmarEliminacion(
    BuildContext context,
    Comunicado comunicado,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar comunicado'),
        content: Text(
          '¿Quieres eliminar “${comunicado.titulo}”? Esta acción no se puede '
          'deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;
    if (!context.mounted) return;

    context.read<ComunicadosBloc>().add(
      ComunicadoEliminarSolicitado(comunicado.id),
    );
  }

  Future<void> _abrirAdjunto(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final destino = uri.hasScheme
        ? uri
        : Uri.parse('${AppConfig.apiBaseUrl}$url');

    final abierto = await launchUrl(
      destino,
      mode: LaunchMode.externalApplication,
    );

    if (!abierto && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el adjunto.')),
        );
    }
  }
}

class _CargandoComunicados extends StatelessWidget {
  const _CargandoComunicados();

  @override
  Widget build(BuildContext context) {
    return const AppContent(
      child: AppScrollView(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }
}

class _SelectorVista extends StatelessWidget {
  const _SelectorVista({
    required this.vista,
    required this.pendientes,
    required this.onCambiar,
  });

  final VistaComunicados vista;
  final int pendientes;
  final ValueChanged<VistaComunicados> onCambiar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _BotonVista(
          label: 'Tablero',
          icon: Icons.dashboard_outlined,
          selected: vista == VistaComunicados.tablero,
          onTap: () => onCambiar(VistaComunicados.tablero),
        ),
        _BotonVista(
          label: pendientes > 0 ? 'Gestión ($pendientes)' : 'Gestión',
          icon: Icons.tune_outlined,
          selected: vista == VistaComunicados.gestion,
          onTap: () => onCambiar(VistaComunicados.gestion),
        ),
      ],
    );
  }
}

class _FiltrosCategoria extends StatelessWidget {
  const _FiltrosCategoria({
    required this.seleccionada,
    required this.onSeleccionar,
  });

  final CategoriaComunicado? seleccionada;
  final ValueChanged<CategoriaComunicado?> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _BotonVista(
          label: 'Todas',
          selected: seleccionada == null,
          onTap: () => onSeleccionar(null),
        ),
        ...CategoriaComunicado.values.map(
          (categoria) => _BotonVista(
            label: categoria.etiqueta,
            selected: seleccionada == categoria,
            onTap: () => onSeleccionar(categoria),
          ),
        ),
      ],
    );
  }
}

class _BotonVista extends StatelessWidget {
  const _BotonVista({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: selected ? palette.primary : palette.surfaceAlt,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? palette.background : palette.inkMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? palette.background : palette.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
