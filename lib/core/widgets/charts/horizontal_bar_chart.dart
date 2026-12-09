import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/design_tokens.dart';

class BarraHorizontal {
  const BarraHorizontal({
    required this.etiqueta,
    required this.valor,
    required this.color,
    this.valorTexto,
    this.onTap,
  });

  final String etiqueta;
  final double valor;
  final Color color;
  final String? valorTexto;
  final VoidCallback? onTap;
}

class HorizontalBarChart extends StatelessWidget {
  const HorizontalBarChart({
    super.key,
    required this.barras,
    this.altoBarra = 9,
    this.mensajeVacio = 'Sin datos para mostrar.',
  });

  final List<BarraHorizontal> barras;
  final double altoBarra;
  final String mensajeVacio;

  @override
  Widget build(BuildContext context) {
    if (barras.isEmpty) {
      return Text(
        mensajeVacio,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: context.palette.inkMuted,
        ),
      );
    }

    final maximo = barras.fold<double>(
      0,
      (actual, barra) => barra.valor > actual ? barra.valor : actual,
    );
    final divisor = maximo <= 0 ? 1 : maximo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < barras.length; i++) ...[
          _BarraItem(
            barra: barras[i],
            proporcion: barras[i].valor <= 0
                ? 0
                : (barras[i].valor / divisor).clamp(0.0, 1.0),
            altoBarra: altoBarra,
          ),
          if (i < barras.length - 1) const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _BarraItem extends StatelessWidget {
  const _BarraItem({
    required this.barra,
    required this.proporcion,
    required this.altoBarra,
  });

  final BarraHorizontal barra;
  final double proporcion;
  final double altoBarra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    final contenido = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                barra.etiqueta,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              barra.valorTexto ?? _formatearValor(barra.valor),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (barra.onTap != null)
              Icon(Icons.chevron_right_rounded, size: 18, color: p.inkMuted),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: proporcion,
            minHeight: altoBarra,
            backgroundColor: p.border.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(barra.color),
          ),
        ),
      ],
    );

    if (barra.onTap == null) return contenido;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadii.smAll,
        onTap: barra.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: contenido,
        ),
      ),
    );
  }

  String _formatearValor(double valor) {
    if (valor == valor.roundToDouble()) return valor.toInt().toString();
    return valor.toStringAsFixed(1);
  }
}
