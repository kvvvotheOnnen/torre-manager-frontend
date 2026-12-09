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
import '../../domain/entities/resumen_dashboard_residente.dart';
import '../bloc/resumen_residente_bloc.dart';

class ResumenResidenteDashboardView extends StatelessWidget {
  const ResumenResidenteDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ResumenResidenteBloc>().state;
    final resumen = state.resumen;

    if (state.cargando && resumen == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.tieneError && resumen == null) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos cargar tu resumen',
        message: state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<ResumenResidenteBloc>().add(
          const ResumenResidenteRefrescado(),
        ),
      );
    }

    if (resumen == null || !resumen.tieneDatos) {
      return AppEmptyState(
        icon: Icons.dashboard_customize_outlined,
        title: 'Sin información por ahora',
        message: 'Cuando existan novedades de tu comunidad aparecerán aquí.',
        actionLabel: 'Actualizar',
        onAction: () => context.read<ResumenResidenteBloc>().add(
          const ResumenResidenteRefrescado(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Resumen de tu comunidad',
          subtitle: 'Tus gastos, noticias y votaciones',
          trailing: IconButton(
            tooltip: 'Actualizar resumen',
            onPressed: state.cargando
                ? null
                : () => context.read<ResumenResidenteBloc>().add(
                    const ResumenResidenteRefrescado(),
                  ),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ),
        if (state.cargando) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpacing.sm),
        if (resumen.deudas != null) ...[
          _TarjetaGastosComunes(resumen: resumen),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (resumen.noticias.isNotEmpty) ...[
          _TarjetaNoticias(noticias: resumen.noticias),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (resumen.votaciones.isNotEmpty)
          _TarjetaVotaciones(votaciones: resumen.votaciones),
      ],
    );
  }
}

class _TarjetaGastosComunes extends StatelessWidget {
  const _TarjetaGastosComunes({required this.resumen});

  final ResumenDashboardResidente resumen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final deudas = resumen.deudas!;
    final proximo = resumen.proximoGastoComun;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Gastos comunes',
            subtitle: deudas.tieneDeuda
                ? 'Tienes un saldo pendiente'
                : 'Estás al día con tus pagos',
            trailing: IconButton(
              tooltip: 'Ver mis gastos comunes',
              onPressed: () => context.push(AppRoutes.residenteGastos),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _DatoFinanciero(
            icon: deudas.tieneDeuda
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            label: 'Deuda pendiente',
            value: deudas.tieneDeuda
                ? formatearPrecio(deudas.totalPendiente)
                : 'Sin deudas',
            color: deudas.tieneDeuda ? p.danger : p.success,
          ),
          if (proximo != null) ...[
            const SizedBox(height: AppSpacing.md),
            _DatoFinanciero(
              icon: Icons.event_available_outlined,
              label: 'Próximo gasto común',
              value: proximo.periodoNombre,
              detalle:
                  '${proximo.fechaGeneracion == null ? 'Sin fecha' : 'Generada el ${formatearFecha(proximo.fechaGeneracion)}'} · ${formatearPrecio(proximo.monto)}',
              color: p.primary,
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'No hay gastos comunes pendientes.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _TarjetaNoticias extends StatelessWidget {
  const _TarjetaNoticias({required this.noticias});

  final List<NoticiaResumenDashboard> noticias;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Últimas noticias',
            subtitle: 'Información de tu comunidad',
            trailing: IconButton(
              tooltip: 'Ver alertas y noticias',
              onPressed: () => context.push(AppRoutes.alertasNoticias),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...noticias.map(
            (noticia) => InkWell(
              borderRadius: AppRadii.mdAll,
              onTap: () => context.push(AppRoutes.alertasNoticias),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Icon(Icons.article_outlined, size: 20, color: p.primary),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        noticia.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.inkMuted),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaVotaciones extends StatelessWidget {
  const _TarjetaVotaciones({required this.votaciones});

  final List<VotacionResumenDashboard> votaciones;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Votaciones',
            subtitle: 'Decisiones de tu condominio',
            trailing: IconButton(
              tooltip: 'Ver votaciones',
              onPressed: () => context.push(AppRoutes.votaciones),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...votaciones.map((votacion) {
            final color = _colorEstado(context, votacion.estadoVisual);
            return InkWell(
              borderRadius: AppRadii.mdAll,
              onTap: () => context.push(AppRoutes.votaciones),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      key: ValueKey('votacion_estado_${votacion.id}'),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            votacion.titulo,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _detalleVotacion(votacion),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: p.inkMuted),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.inkMuted),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _colorEstado(BuildContext context, EstadoVisualVotacion estado) {
    final p = context.palette;
    return switch (estado) {
      EstadoVisualVotacion.vigente => p.success,
      EstadoVisualVotacion.porCaducar => p.accent,
      EstadoVisualVotacion.finalizada => p.danger,
    };
  }

  String _detalleVotacion(VotacionResumenDashboard votacion) {
    final etiqueta = switch (votacion.estadoVisual) {
      EstadoVisualVotacion.vigente => 'Vigente',
      EstadoVisualVotacion.porCaducar => 'Por caducar',
      EstadoVisualVotacion.finalizada => 'Finalizada',
    };

    final fecha = votacion.fechaFin == null
        ? ''
        : ' · ${formatearFecha(votacion.fechaFin)}';

    final dias = votacion.estadoVisual.esFinalizada
        ? ''
        : ' · ${votacion.diasRestantes} ${votacion.diasRestantes == 1 ? 'día' : 'días'}';

    return '$etiqueta$dias$fecha';
  }
}

class _DatoFinanciero extends StatelessWidget {
  const _DatoFinanciero({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.detalle,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Container(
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
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detalle != null)
                  Text(
                    detalle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
