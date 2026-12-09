import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../bloc/boletas_gasto_comun_bloc.dart';
import '../widgets/pagos_gasto_comun_view.dart';

class HistorialPagosGastoComunScreen extends StatefulWidget {
  const HistorialPagosGastoComunScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<HistorialPagosGastoComunScreen> createState() =>
      _HistorialPagosGastoComunScreenState();
}

class _HistorialPagosGastoComunScreenState
    extends State<HistorialPagosGastoComunScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoletasGastoComunBloc>().add(const BoletasSolicitadas());
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    });
  }

  @override
  Widget build(BuildContext context) {
    final funciones = context
        .watch<FuncionesDashboardBloc>()
        .state
        .funciones;

    return ShellFunciones(
      usuario: widget.usuario,
      funciones: funciones,
      location: GoRouterState.of(context).matchedLocation,
      titulo: 'Historial de pagos',
      body: BlocBuilder<BoletasGastoComunBloc, BoletasGastoComunState>(
        builder: (context, state) {
          if (state.cargando && state.estadoCuenta == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.tieneError && state.estadoCuenta == null) {
            return Center(
              child: AppEmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'No pudimos cargar el historial',
                message:
                    state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
                actionLabel: 'Reintentar',
                onAction: () => context.read<BoletasGastoComunBloc>().add(
                  const BoletasSolicitadas(),
                ),
              ),
            );
          }

          final estado = state.estadoCuenta;

          if (estado == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final pagos = estado.pagos;

          return AppContent(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<BoletasGastoComunBloc>().add(
                  const BoletasSolicitadas(),
                );
              },
              child: AppScrollView(
                children: [
                  SectionHeader(
                    title: 'Historial de pagos',
                    subtitle:
                        'Pagos e intentos de pago de gasto común de tus unidades',
                    trailing: StatusPill(
                      label: '${pagos.length} movimiento(s)',
                      color: context.palette.primary,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (pagos.isEmpty)
                    const AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Sin pagos registrados',
                      message:
                          'Cuando inicies o completes un pago de gasto común, '
                          'quedará registrado aquí.',
                    )
                  else
                    PagosGastoComunView(pagos: pagos),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
