import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/comunicado.dart';
import '../utils/estilo_comunicado.dart';
import '../utils/formato_comunicado.dart';

class ComunicadoHistorialCard extends StatelessWidget {
  const ComunicadoHistorialCard({
    super.key,
    required this.comunicado,
    this.procesando = false,
    this.onResolver,
    this.onEliminar,
    this.onVerAdjunto,
  });

  final Comunicado comunicado;
  final bool procesando;
  final VoidCallback? onResolver;
  final VoidCallback? onEliminar;
  final VoidCallback? onVerAdjunto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final tipoColor = colorTipoComunicado(context, comunicado.tipo);
    final estadoColor = colorEstadoComunicado(context, comunicado.estado);
    final metricas = comunicado.metricas;

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: comunicado.tipoEtiqueta,
                color: tipoColor,
                icon: comunicado.esAlerta
                    ? Icons.warning_amber_rounded
                    : Icons.campaign_outlined,
                compact: true,
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusPill(
                label: comunicado.estadoEtiqueta,
                color: estadoColor,
                compact: true,
              ),
              const Spacer(),
              Text(
                fechaComunicado(comunicado.creadoEn),
                style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            comunicado.titulo,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.people_outline, size: 15, color: p.inkMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  comunicado.destinatariosEtiqueta,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: p.inkMuted,
                  ),
                ),
              ),
              if (comunicado.tieneAdjunto && onVerAdjunto != null)
                TextButton.icon(
                  onPressed: onVerAdjunto,
                  icon: const Icon(Icons.attach_file_rounded, size: 16),
                  label: const Text('Adjunto'),
                ),
            ],
          ),
          if (metricas != null) ...[
            const SizedBox(height: AppSpacing.md),
            _ProgresoLectura(metricas: metricas),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(color: p.border),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (procesando)
                const Padding(
                  padding: EdgeInsets.only(right: AppSpacing.sm),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              if (comunicado.puedeResolver && onResolver != null)
                OutlinedButton.icon(
                  onPressed: procesando ? null : onResolver,
                  icon: const Icon(Icons.task_alt_outlined, size: 18),
                  label: const Text('Marcar resuelta'),
                ),
              if (comunicado.puedeEliminar && onEliminar != null) ...[
                const SizedBox(width: AppSpacing.sm),
                TextButton.icon(
                  onPressed: procesando ? null : onEliminar,
                  style: TextButton.styleFrom(foregroundColor: p.danger),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Eliminar'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgresoLectura extends StatelessWidget {
  const _ProgresoLectura({required this.metricas});

  final MetricasLectura metricas;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final avance = metricas.porcentaje.clamp(0, 100) / 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Confirmación de lectura',
              style: theme.textTheme.labelMedium?.copyWith(color: p.inkMuted),
            ),
            const Spacer(),
            Text(
              '${metricas.porcentaje}% '
              '(${metricas.unidadesLeidas}/${metricas.totalUnidades})',
              style: theme.textTheme.labelMedium?.copyWith(
                color: p.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: avance,
            minHeight: 7,
            backgroundColor: p.border,
            valueColor: AlwaysStoppedAnimation<Color>(p.success),
          ),
        ),
      ],
    );
  }
}
