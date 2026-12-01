import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/boleta_gasto_comun.dart';
import '../bloc/boletas_gasto_comun_bloc.dart';

class MisGastosComunesScreen extends StatefulWidget {
  const MisGastosComunesScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<MisGastosComunesScreen> createState() => _MisGastosComunesScreenState();
}

class _MisGastosComunesScreenState extends State<MisGastosComunesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoletasGastoComunBloc>().add(const BoletasSolicitadas());
    });
  }

  void _volver() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _volver,
        ),
        title: const Text('Gastos comunes'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocConsumer<BoletasGastoComunBloc, BoletasGastoComunState>(
        listenWhen: (previous, current) =>
            current.mensaje != null && current.mensaje != previous.mensaje,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
          context.read<BoletasGastoComunBloc>().add(
            const MensajeBoletasConsumido(),
          );
        },
        builder: (context, state) {
          if (state.cargando && state.boletas.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.tieneError && state.boletas.isEmpty) {
            return Center(
              child: AppEmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'No pudimos cargar tus boletas',
                message:
                    state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
                actionLabel: 'Reintentar',
                onAction: () => context.read<BoletasGastoComunBloc>().add(
                  const BoletasSolicitadas(),
                ),
              ),
            );
          }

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
                    title: 'Mis gastos comunes',
                    subtitle: 'Boletas mensuales de tus unidades',
                    trailing: StatusPill(
                      label: '${state.boletas.length} boleta(s)',
                      color: context.palette.primary,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (state.boletas.isEmpty)
                    const AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Sin gastos comunes disponibles',
                      message:
                          'Cuando la administración genere la boleta del mes, '
                          'aparecerá aquí.',
                    )
                  else
                    ...state.boletas.map(
                      (boleta) => _TarjetaBoleta(
                        boleta: boleta,
                        onTap: () => _mostrarDetalle(context, boleta),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _mostrarDetalle(BuildContext context, BoletaGastoComun boleta) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _DetalleBoleta(boleta: boleta),
    );
  }
}

class _TarjetaBoleta extends StatelessWidget {
  const _TarjetaBoleta({required this.boleta, required this.onTap});

  final BoletaGastoComun boleta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: p.brand,
                borderRadius: AppRadii.mdAll,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    boleta.periodoNombre,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${boleta.agrupacion ?? ''} · ${boleta.unidadIdentificador}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatearPrecio(boleta.totalAPagar),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                StatusPill(
                  label: boleta.estado.toUpperCase(),
                  color: p.accent,
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetalleBoleta extends StatelessWidget {
  const _DetalleBoleta({required this.boleta});

  final BoletaGastoComun boleta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Gasto común ${boleta.periodoNombre}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${boleta.agrupacion ?? ''} · ${boleta.unidadIdentificador} · '
              '${boleta.clasificacion}',
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            _fila(context, 'Gastos ordinarios', boleta.cobroOrdinario),
            _fila(context, 'Gastos extraordinarios', boleta.cobroExtraordinario),
            _fila(context, 'Fondo de reserva', boleta.cobroFondoReserva),
            if (boleta.cobroConsumo > 0)
              _fila(context, 'Consumo individual', boleta.cobroConsumo),
            if (boleta.montoUsoInstalaciones > 0)
              _fila(
                context,
                'Uso de instalaciones',
                boleta.montoUsoInstalaciones,
              ),
            if (boleta.montoMultas > 0)
              _fila(context, 'Multas', boleta.montoMultas),
            if (boleta.saldoAnterior > 0)
              _fila(context, 'Saldo anterior', boleta.saldoAnterior),
            if (boleta.interesMora > 0)
              _fila(context, 'Interés por mora', boleta.interesMora),
            const Divider(height: AppSpacing.xl),
            _fila(
              context,
              'Total a pagar',
              boleta.totalAPagar,
              destacado: true,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(
    BuildContext context,
    String etiqueta,
    int monto, {
    bool destacado = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: destacado
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            formatearPrecio(monto),
            style: destacado
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
