import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../bloc/votaciones_bloc.dart';
import '../widgets/crear_votacion_dialog.dart';
import '../widgets/votacion_card.dart';

enum VotacionesVista { activas, historial }

class VotacionesScreen extends StatefulWidget {
  const VotacionesScreen({
    super.key,
    required this.usuario,
    required this.vista,
  });

  final Usuario usuario;
  final VotacionesVista vista;

  @override
  State<VotacionesScreen> createState() => _VotacionesScreenState();
}

class _VotacionesScreenState extends State<VotacionesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
      _cargar();
    });
  }

  String _filtro() {
    if (widget.vista == VotacionesVista.historial) return 'historial';

    final rol =
        context.read<TenantBloc>().state.rolActivo ?? widget.usuario.rol;
    return rol == Rol.administrador ? 'todas' : 'activas';
  }

  void _cargar() {
    context.read<VotacionesBloc>().add(
      VotacionesSolicitadas(filtro: _filtro()),
    );
  }

  Future<void> _crear() async {
    final data = await showDialog<CrearVotacionData>(
      context: context,
      builder: (_) => const CrearVotacionDialog(),
    );

    if (data == null || !mounted) return;

    context.read<VotacionesBloc>().add(
      VotacionCreada(
        titulo: data.titulo,
        descripcion: data.descripcion,
        fechaInicio: data.fechaInicio,
        fechaFin: data.fechaFin,
        opciones: data.opciones,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;
    final rolActivo =
        context.watch<TenantBloc>().state.rolActivo ?? widget.usuario.rol;
    final esAdmin = rolActivo == Rol.administrador;
    final location = GoRouterState.of(context).matchedLocation;
    final esHistorial = widget.vista == VotacionesVista.historial;

    return BlocListener<VotacionesBloc, VotacionesState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && actual.mensaje != anterior.mensaje,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
      },
      child: ShellFunciones(
        usuario: widget.usuario,
        funciones: funciones,
        location: location,
        titulo: esHistorial ? 'Historial de votaciones' : 'Votaciones',
        extras: [
          AppNavSection(
            title: 'Votaciones',
            items: [
              AppNavItem(
                label: 'Activas',
                icon: Icons.how_to_vote_outlined,
                selected: !esHistorial,
                onTap: () => context.go(AppRoutes.votaciones),
              ),
              AppNavItem(
                label: 'Historial',
                icon: Icons.history_rounded,
                selected: esHistorial,
                onTap: () => context.go(AppRoutes.votacionesHistorial),
              ),
            ],
          ),
        ],
        floatingActionButton: esAdmin && !esHistorial
            ? FloatingActionButton.extended(
                onPressed: _crear,
                icon: const Icon(Icons.add),
                label: const Text('Crear votación'),
              )
            : null,
        body: _Contenido(
          esHistorial: esHistorial,
          esAdmin: esAdmin,
          onRecargar: _cargar,
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.esHistorial,
    required this.esAdmin,
    required this.onRecargar,
  });

  final bool esHistorial;
  final bool esAdmin;
  final VoidCallback onRecargar;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VotacionesBloc, VotacionesState>(
      builder: (context, state) {
        final cargando = state.status == VotacionesStatus.cargando;
        final guardando = state.status == VotacionesStatus.guardando;
        final votaciones = state.votaciones;

        if (cargando && votaciones.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == VotacionesStatus.error && votaciones.isEmpty) {
          return Center(
            child: AppEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'No pudimos cargar las votaciones',
              message: state.mensaje ?? 'Inténtalo nuevamente.',
              actionLabel: 'Reintentar',
              onAction: onRecargar,
            ),
          );
        }

        if (votaciones.isEmpty) {
          return Center(
            child: AppEmptyState(
              icon: Icons.how_to_vote_outlined,
              title: esHistorial
                  ? 'Aún no hay votaciones cerradas'
                  : 'No hay votaciones activas',
              message: esHistorial
                  ? 'Las votaciones finalizadas aparecerán aquí con sus resultados.'
                  : 'Cuando la administración publique una votación, aparecerá aquí.',
            ),
          );
        }

        return AppContent(
          maxWidth: 860,
          child: RefreshIndicator(
            onRefresh: () async => onRecargar(),
            child: AppScrollView(
              children: [
                SectionHeader(
                  title: esHistorial ? 'Historial de votaciones' : 'Votaciones',
                  subtitle: esHistorial
                      ? 'Resultados de las votaciones finalizadas'
                      : 'Votaciones del condominio',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < votaciones.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  VotacionCard(
                    votacion: votaciones[i],
                    guardando: guardando,
                    onVotar: (opcionId) => context.read<VotacionesBloc>().add(
                      VotoEmitido(
                        votacionId: votaciones[i].id,
                        opcionId: opcionId,
                      ),
                    ),
                  ),
                ],
                if (esAdmin) const SizedBox(height: 96),
              ],
            ),
          ),
        );
      },
    );
  }
}
