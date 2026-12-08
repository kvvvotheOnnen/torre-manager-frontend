import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/entities/metricas_operativas_dashboard.dart';
import '../bloc/metricas_dashboard_bloc.dart';

class MetricasOperativasDashboardView extends StatelessWidget {
  const MetricasOperativasDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MetricasDashboardBloc>().state;
    final metricas = state.metricas;

    if (state.cargando && metricas == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.tieneError && metricas == null) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos cargar las métricas',
        message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    if (metricas == null || !metricas.tieneDatos) {
      return AppEmptyState(
        icon: Icons.insights_outlined,
        title: 'Sin métricas disponibles',
        message:
            'Cuando existan datos operativos del proyecto aparecerán aquí.',
        actionLabel: 'Actualizar',
        onAction: () => context.read<MetricasDashboardBloc>().add(
          const MetricasDashboardRefrescadas(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Resumen operativo',
          subtitle: 'Métricas de interés de la comunidad',
          trailing: IconButton(
            tooltip: 'Actualizar métricas',
            onPressed: state.cargando
                ? null
                : () => context.read<MetricasDashboardBloc>().add(
                    const MetricasDashboardRefrescadas(),
                  ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
        if (state.cargando) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpacing.sm),
        if (metricas.gastosComunes != null) ...[
          _SeccionGastosComunes(metricas: metricas.gastosComunes!),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (metricas.votaciones != null) ...[
          _SeccionVotaciones(metricas: metricas.votaciones!),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (metricas.unidades != null) ...[
          _SeccionUnidades(metricas: metricas.unidades!),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (_tienePendientes(metricas)) _SeccionPendientes(metricas: metricas),
      ],
    );
  }

  bool _tienePendientes(MetricasOperativasDashboard metricas) {
    return metricas.reservasPendientes != null ||
        metricas.paquetesPendientes != null ||
        metricas.publicacionesPendientes != null;
  }
}

class _SeccionGastosComunes extends StatelessWidget {
  const _SeccionGastosComunes({required this.metricas});

  final MetricasGastosComunesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final porcentaje = metricas.porcentajePagado.clamp(0, 100).toDouble();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Gastos comunes',
            subtitle: metricas.periodoNombre ?? 'Sin períodos generados',
            trailing: IconButton(
              tooltip: 'Ver gastos comunes',
              onPressed: () => context.push(AppRoutes.gastosComunes),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricasWrap(
            children: [
              _MetricaTile(
                icon: Icons.check_circle_outline_rounded,
                label: 'Unidades pagadas',
                value: '${metricas.unidadesPagadas}/${metricas.totalUnidades}',
                color: p.success,
              ),
              _MetricaTile(
                icon: Icons.percent_rounded,
                label: 'Porcentaje pagado',
                value: '${porcentaje.toStringAsFixed(1).replaceAll('.', ',')}%',
                color: p.accent,
              ),
              _MetricaTile(
                icon: Icons.payments_outlined,
                label: 'Recaudado',
                value: formatearPrecio(metricas.montoRecaudado),
                color: p.primary,
              ),
              _MetricaTile(
                icon: Icons.receipt_long_outlined,
                label: 'Gastos ordinarios',
                value: formatearPrecio(metricas.montoGastosOrdinarios),
                color: p.primaryDeep,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: porcentaje / 100,
              minHeight: 8,
              backgroundColor: p.border.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(p.success),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeccionVotaciones extends StatelessWidget {
  const _SeccionVotaciones({required this.metricas});

  final MetricasVotacionesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Votaciones',
            subtitle: 'Estado de las votaciones del condominio',
            trailing: IconButton(
              tooltip: 'Ver votaciones',
              onPressed: () => context.push(AppRoutes.votaciones),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricasWrap(
            children: [
              _MetricaTile(
                icon: Icons.how_to_vote_outlined,
                label: 'Activas',
                value: '${metricas.activas}',
                color: p.success,
              ),
              _MetricaTile(
                icon: Icons.schedule_rounded,
                label: 'Programadas',
                value: '${metricas.programadas}',
                color: p.primary,
              ),
              _MetricaTile(
                icon: Icons.history_rounded,
                label: 'Cerradas',
                value: '${metricas.cerradas}',
                color: p.inkMuted,
              ),
              _MetricaTile(
                icon: Icons.how_to_reg_rounded,
                label: 'Votos emitidos',
                value: '${metricas.totalVotos}',
                color: p.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeccionUnidades extends StatelessWidget {
  const _SeccionUnidades({required this.metricas});

  final MetricasUnidadesDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = metricas.total;
    final proporcion = total <= 0 ? 0.0 : metricas.conResidentes / total;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Unidades y residentes',
            subtitle: 'Cobertura de unidades con vínculos activos',
            trailing: IconButton(
              tooltip: 'Gestionar residentes',
              onPressed: () => context.push(AppRoutes.solicitudesResidente),
              icon: const Icon(Icons.people_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricasWrap(
            children: [
              _MetricaTile(
                icon: Icons.home_work_outlined,
                label: 'Con residentes',
                value: '${metricas.conResidentes}',
                color: p.success,
              ),
              _MetricaTile(
                icon: Icons.home_outlined,
                label: 'Sin residentes',
                value: '${metricas.sinResidentes}',
                color: p.danger,
              ),
              _MetricaTile(
                icon: Icons.apartment_rounded,
                label: 'Total de unidades',
                value: '$total',
                color: p.primary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: proporcion.clamp(0, 1),
              minHeight: 8,
              backgroundColor: p.border.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(p.success),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeccionPendientes extends StatelessWidget {
  const _SeccionPendientes({required this.metricas});

  final MetricasOperativasDashboard metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Pendientes de operación',
            subtitle: 'Tareas que requieren atención',
          ),
          const SizedBox(height: AppSpacing.md),
          _MetricasWrap(
            children: [
              if (metricas.reservasPendientes != null)
                _MetricaTile(
                  icon: Icons.event_note_outlined,
                  label: 'Reservas por aprobar',
                  value: '${metricas.reservasPendientes}',
                  color: p.accent,
                  onTap: () => context.push(AppRoutes.reservas),
                ),
              if (metricas.paquetesPendientes != null)
                _MetricaTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Paquetes sin retirar',
                  value: '${metricas.paquetesPendientes}',
                  color: p.primary,
                  onTap: () => context.push(AppRoutes.paqueteriaGestion),
                ),
              if (metricas.publicacionesPendientes != null)
                _MetricaTile(
                  icon: Icons.storefront_outlined,
                  label: 'Marketplace por aprobar',
                  value: '${metricas.publicacionesPendientes}',
                  color: p.primaryDeep,
                  onTap: () => context.push(AppRoutes.marketplace),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricasWrap extends StatelessWidget {
  const _MetricasWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 1040
            ? 4
            : constraints.maxWidth >= 700
            ? 2
            : 1;
        const separacion = AppSpacing.md;
        final ancho =
            (constraints.maxWidth - separacion * (columnas - 1)) / columnas;

        return Wrap(
          spacing: separacion,
          runSpacing: separacion,
          children: children
              .map((child) => SizedBox(width: ancho, child: child))
              .toList(),
        );
      },
    );
  }
}

class _MetricaTile extends StatelessWidget {
  const _MetricaTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final contenido = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: p.inkMuted),
        ],
      ),
    );

    if (onTap == null) return contenido;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: contenido,
      ),
    );
  }
}
