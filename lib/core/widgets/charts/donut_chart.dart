import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/design_tokens.dart';

class DonutSegmento {
  const DonutSegmento({
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  final String etiqueta;
  final double valor;
  final Color color;

  @override
  bool operator ==(Object other) {
    return other is DonutSegmento &&
        other.etiqueta == etiqueta &&
        other.valor == valor &&
        other.color == color;
  }

  @override
  int get hashCode => Object.hash(etiqueta, valor, color);
}

class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segmentos,
    this.size = 128,
    this.grosor = 14,
    this.centro,
    this.fondo,
  });

  final List<DonutSegmento> segmentos;
  final double size;
  final double grosor;
  final Widget? centro;
  final Color? fondo;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final total = segmentos.fold<double>(0, (suma, item) => suma + item.valor);

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _DonutPainter(
                segmentos: segmentos,
                total: total,
                grosor: grosor,
                fondo: fondo ?? p.border,
              ),
            ),
            ?centro,
          ],
        ),
      ),
    );
  }
}

class DonutLegend extends StatelessWidget {
  const DonutLegend({
    super.key,
    required this.segmentos,
    this.mostrarValores = true,
    this.compacto = false,
  });

  final List<DonutSegmento> segmentos;
  final bool mostrarValores;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final segmento in segmentos) ...[
          Row(
            mainAxisSize: compacto ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: segmento.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (compacto)
                Flexible(
                  child: Text(
                    segmento.etiqueta,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                )
              else
                Expanded(
                  child: Text(
                    segmento.etiqueta,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ),
              if (mostrarValores) ...[
                if (compacto) const SizedBox(width: AppSpacing.sm),
                Text(
                  _formatearNumero(segmento.valor),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  String _formatearNumero(double valor) {
    if (valor == valor.roundToDouble()) return valor.toInt().toString();
    return valor.toStringAsFixed(1);
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segmentos,
    required this.total,
    required this.grosor,
    required this.fondo,
  });

  final List<DonutSegmento> segmentos;
  final double total;
  final double grosor;
  final Color fondo;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = (size.shortestSide - grosor) / 2;
    final rect = Rect.fromCircle(center: centro, radius: radio);

    final base = Paint()
      ..color = fondo.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, base);

    if (total <= 0) return;

    var inicio = -math.pi / 2;
    for (final segmento in segmentos) {
      if (segmento.valor <= 0) continue;

      final barrido = math.pi * 2 * (segmento.valor / total);
      final paint = Paint()
        ..color = segmento.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect, inicio, barrido, false, paint);
      inicio += barrido;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.total != total ||
        oldDelegate.grosor != grosor ||
        oldDelegate.fondo != fondo ||
        !listEquals(oldDelegate.segmentos, segmentos);
  }
}
