import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../../domain/entities/mi_informacion.dart';
import '../bloc/residente_mi_informacion_bloc.dart';
import '../widgets/credencial_residente_card.dart';
import '../widgets/unidad_vinculada_card.dart';

class MiInformacionScreen extends StatefulWidget {
  const MiInformacionScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<MiInformacionScreen> createState() => _MiInformacionScreenState();
}

class _MiInformacionScreenState extends State<MiInformacionScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ResidenteMiInformacionBloc>().add(
        const ResidenteMiInformacionSolicitada(),
      );
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _recargar() {
    context.read<ResidenteMiInformacionBloc>().add(
      const ResidenteMiInformacionSolicitada(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;
    final proyectoActivoId = context.select<TenantBloc, String?>(
      (bloc) => bloc.state.proyectoActivoId,
    );

    return ShellFunciones(
      usuario: widget.usuario,
      funciones: funciones,
      location: GoRouterState.of(context).matchedLocation,
      titulo: 'Mi información',
      body:
          BlocBuilder<ResidenteMiInformacionBloc, ResidenteMiInformacionState>(
            builder: (context, state) {
              final info = state.informacion;
              final cargando =
                  state.status == ResidenteMiInformacionStatus.cargando ||
                  state.status == ResidenteMiInformacionStatus.inicial;

              if (cargando && info == null) {
                return const _CargandoMiInformacion();
              }

              if (state.status == ResidenteMiInformacionStatus.error &&
                  info == null) {
                return Center(
                  child: AppEmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'No pudimos cargar tu información',
                    message:
                        state.mensaje ??
                        'Revisa tu conexión e inténtalo nuevamente.',
                    actionLabel: 'Reintentar',
                    onAction: _recargar,
                  ),
                );
              }

              final vigentes =
                  info?.unidadesVigentesEn(proyectoActivoId) ?? const [];

              return AppContent(
                maxWidth: 620,
                child: RefreshIndicator(
                  onRefresh: () async => _recargar(),
                  child: AppScrollView(
                    controller: _scrollController,
                    children: [
                      CredencialResidenteCard(
                        usuario: widget.usuario,
                        unidades: vigentes,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _UnidadesSection(unidades: vigentes),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

class _UnidadesSection extends StatelessWidget {
  const _UnidadesSection({required this.unidades});

  final List<UnidadVinculada> unidades;

  @override
  Widget build(BuildContext context) {
    final subtitulo = switch (unidades.length) {
      0 => 'Sin unidad activa',
      1 => 'Unidad actual',
      final n => '$n unidades actuales',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Unidades vinculadas', subtitle: subtitulo),
        const SizedBox(height: AppSpacing.sm),
        if (unidades.isEmpty)
          const AppEmptyState(
            icon: Icons.apartment_outlined,
            title: 'No tienes una unidad activa',
            message:
                'Cuando la administración active tu unidad, aparecerá aquí.',
          )
        else
          UnidadVinculadaCard(unidades: unidades),
      ],
    );
  }
}

class _CargandoMiInformacion extends StatelessWidget {
  const _CargandoMiInformacion();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    Widget bloque({double? height, double? width}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: p.surfaceStrong.withValues(alpha: 0.5),
          borderRadius: AppRadii.mdAll,
        ),
      );
    }

    return AppContent(
      maxWidth: 620,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bloque(height: 116),
            const SizedBox(height: AppSpacing.xl),
            bloque(height: 180),
            const SizedBox(height: AppSpacing.xl),
            bloque(height: 140),
          ],
        ),
      ),
    );
  }
}
