import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/comunicado.dart';
import '../utils/estilo_comunicado.dart';
import '../utils/formato_comunicado.dart';

class ComunicadoCard extends StatelessWidget {
  const ComunicadoCard({
    super.key,
    required this.comunicado,
    this.onOcultar,
    this.onVerAdjunto,
    this.mostrarMetricas = false,
  });

  final Comunicado comunicado;
  final VoidCallback? onOcultar;
  final VoidCallback? onVerAdjunto;
  final bool mostrarMetricas;

  @override
  Widget build(BuildContext context) {
    if (comunicado.esAlerta) return _alerta(context);

    final p = context.palette;
    final theme = Theme.of(context);
    final categoriaColor = colorCategoriaComunicado(
      context,
      comunicado.categoria,
    );

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Etiqueta(
                texto: comunicado.categoriaEtiqueta,
                color: categoriaColor,
                icono: iconoCategoriaComunicado(comunicado.categoria),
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            comunicado.mensaje,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: p.inkMuted,
              height: 1.45,
            ),
          ),
          if (comunicado.tieneAdjunto) ...[
            const SizedBox(height: AppSpacing.md),
            _Adjunto(
              nombre: comunicado.archivoNombre ?? 'Documento adjunto',
              onAbrir: onVerAdjunto,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(color: p.border),
          const SizedBox(height: AppSpacing.sm),
          if (mostrarMetricas && comunicado.tieneMetricas)
            _Metricas(metricas: comunicado.metricas!)
          else
            Row(
              children: [
                Icon(Icons.people_outline, size: 16, color: p.inkMuted),
                const SizedBox(width: 6),
                Text(
                  comunicado.destinatariosEtiqueta,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _alerta(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final borde = Border.all(color: p.danger.withValues(alpha: 0.4));

    return ClipRRect(
      borderRadius: AppRadii.lgAll,
      child: Container(
        decoration: BoxDecoration(
          color: p.danger.withValues(alpha: p.isDark ? 0.13 : 0.07),
          border: borde,
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4, color: p.danger),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusPill(
                        label: 'URGENTE',
                        color: p.danger,
                        icon: Icons.warning_amber_rounded,
                        compact: true,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          '${haceCuantoComunicado(comunicado.creadoEn)} · '
                          '${comunicado.destinatariosEtiqueta}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: p.inkMuted,
                          ),
                        ),
                      ),
                      if (onOcultar != null)
                        IconButton(
                          tooltip: 'Ocultar durante esta sesión',
                          onPressed: onOcultar,
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: p.danger,
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          comunicado.titulo,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          comunicado.mensaje,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: p.ink,
                            height: 1.45,
                          ),
                        ),
                        if (comunicado.tieneAdjunto) ...[
                          const SizedBox(height: AppSpacing.md),
                          _Adjunto(
                            nombre:
                                comunicado.archivoNombre ?? 'Documento adjunto',
                            onAbrir: onVerAdjunto,
                            color: p.danger,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({
    required this.texto,
    required this.color,
    required this.icono,
  });

  final String texto;
  final Color color;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            texto,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Adjunto extends StatelessWidget {
  const _Adjunto({required this.nombre, this.onAbrir, this.color});

  final String nombre;
  final VoidCallback? onAbrir;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final colorFinal = color ?? p.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: AppRadii.smAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Icon(Icons.attach_file_rounded, size: 18, color: colorFinal),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.ink),
            ),
          ),
          if (onAbrir != null)
            TextButton(onPressed: onAbrir, child: const Text('Abrir')),
        ],
      ),
    );
  }
}

class _Metricas extends StatelessWidget {
  const _Metricas({required this.metricas});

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
            Icon(Icons.visibility_outlined, size: 16, color: p.success),
            const SizedBox(width: 6),
            Text(
              'Leído por ${metricas.unidadesLeidas} de '
              '${metricas.totalUnidades} unidades',
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
            const Spacer(),
            Text(
              '${metricas.porcentaje}%',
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
            minHeight: 6,
            backgroundColor: p.border,
            valueColor: AlwaysStoppedAnimation<Color>(p.success),
          ),
        ),
      ],
    );
  }
}
