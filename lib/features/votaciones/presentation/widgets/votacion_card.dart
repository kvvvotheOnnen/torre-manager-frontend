import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/estado_votacion.dart';
import '../../domain/entities/opcion_votacion.dart';
import '../../domain/entities/resultado_votacion.dart';
import '../../domain/entities/votacion.dart';

class VotacionCard extends StatelessWidget {
  const VotacionCard({
    super.key,
    required this.votacion,
    required this.onVotar,
    this.guardando = false,
  });

  final Votacion votacion;
  final ValueChanged<String> onVotar;
  final bool guardando;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final estadoColor = switch (votacion.estado) {
      EstadoVotacion.activa => p.success,
      EstadoVotacion.programada => p.primary,
      EstadoVotacion.cerrada => p.inkMuted,
    };

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  votacion.titulo,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusPill(label: votacion.estado.etiqueta, color: estadoColor),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            votacion.descripcion,
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          _Periodo(
            fechaInicio: votacion.fechaInicio,
            fechaFin: votacion.fechaFin,
          ),
          const SizedBox(height: AppSpacing.md),
          if (votacion.resultados != null)
            _Resultados(
              resultados: votacion.resultados!,
              total: votacion.totalVotos,
            )
          else ...[
            Text(
              votacion.totalVotos == 1
                  ? '1 voto registrado'
                  : '${votacion.totalVotos} votos registrados',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
            if (votacion.yaVoto && votacion.miOpcion != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _MiVoto(opcion: votacion.miOpcion!),
            ] else if (votacion.puedeVotar) ...[
              const SizedBox(height: AppSpacing.md),
              _Opciones(
                opciones: votacion.opciones,
                onVotar: onVotar,
                guardando: guardando,
              ),
            ] else if (votacion.estado == EstadoVotacion.activa) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Solo los propietarios pueden votar en esta votación.',
                style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Periodo extends StatelessWidget {
  const _Periodo({required this.fechaInicio, required this.fechaFin});

  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final inicio = formatearFecha(fechaInicio);
    final fin = formatearFecha(fechaFin);

    return Row(
      children: [
        Icon(Icons.date_range_rounded, size: 16, color: p.inkMuted),
        const SizedBox(width: 6),
        Text(
          '$inicio — $fin',
          style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
        ),
      ],
    );
  }
}

class _Opciones extends StatelessWidget {
  const _Opciones({
    required this.opciones,
    required this.onVotar,
    required this.guardando,
  });

  final List<OpcionVotacion> opciones;
  final ValueChanged<String> onVotar;
  final bool guardando;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final opcion in opciones)
          FilledButton.tonal(
            onPressed: guardando ? null : () => onVotar(opcion.id),
            child: Text(opcion.etiqueta),
          ),
      ],
    );
  }
}

class _MiVoto extends StatelessWidget {
  const _MiVoto({required this.opcion});

  final OpcionVotacion opcion;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: p.success.withValues(alpha: 0.12),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: p.success.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: p.success),
          const SizedBox(width: 6),
          Text(
            'Tu voto: ${opcion.etiqueta}',
            style: theme.textTheme.bodySmall?.copyWith(color: p.ink),
          ),
        ],
      ),
    );
  }
}

class _Resultados extends StatelessWidget {
  const _Resultados({required this.resultados, required this.total});

  final List<ResultadoVotacion> resultados;
  final int total;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          total == 1 ? '1 voto emitido' : '$total votos emitidos',
          style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final resultado in resultados) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  resultado.etiqueta,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(
                '${resultado.votos} · ${resultado.porcentaje.toStringAsFixed(1)}%',
                style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (resultado.porcentaje / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: p.surfaceAlt,
              color: p.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
