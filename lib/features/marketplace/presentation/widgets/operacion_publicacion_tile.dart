import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/estado_publicacion.dart';
import '../../domain/entities/publicacion_marketplace.dart';
import 'precio_publicacion.dart';

/// Fila compacta de una publicación que ya terminó su ciclo de venta.
///
/// No muestra imagen ni descripción para ahorrar espacio; el detalle completo
/// se consulta al tocar la fila.
class OperacionPublicacionTile extends StatelessWidget {
  const OperacionPublicacionTile({
    super.key,
    required this.publicacion,
    required this.onAbrir,
  });

  final PublicacionMarketplace publicacion;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fecha = formatearFecha(publicacion.fechaOperacion);
    final motivo = publicacion.motivoEliminacion;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onAbrir,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      publicacion.titulo,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _EstadoBadge(estado: publicacion.estado),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (publicacion.descripcion.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  publicacion.descripcion,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final datos = [
                    _DatoOperacion(
                      icono: Icons.event_outlined,
                      etiqueta: 'Fecha de operación',
                      valor: fecha.isEmpty ? 'Sin fecha' : fecha,
                    ),
                    _DatoOperacion(
                      icono: Icons.category_outlined,
                      etiqueta: 'Categoría',
                      valor: publicacion.categoria.etiqueta,
                    ),
                    _DatoOperacion(
                      icono: Icons.payments_outlined,
                      etiqueta: 'Precio',
                      valor: textoPrecioPublicacion(publicacion.precio),
                      destacado: true,
                    ),
                  ];

                  if (constraints.maxWidth < 620) {
                    return Wrap(
                      spacing: AppSpacing.lg,
                      runSpacing: AppSpacing.xs,
                      children: datos,
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < datos.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.lg),
                        Expanded(child: datos[i]),
                      ],
                    ],
                  );
                },
              ),
              if (motivo != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Motivo: $motivo',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DatoOperacion extends StatelessWidget {
  const _DatoOperacion({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$etiqueta: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextSpan(
                  text: valor,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: destacado ? FontWeight.bold : FontWeight.w500,
                    color: destacado ? theme.colorScheme.primary : null,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  const _EstadoBadge({required this.estado});

  final EstadoPublicacion estado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (fondo, texto) = switch (estado) {
      EstadoPublicacion.vendida => (
        theme.colorScheme.primaryContainer,
        theme.colorScheme.onPrimaryContainer,
      ),
      EstadoPublicacion.retirada => (
        theme.colorScheme.secondaryContainer,
        theme.colorScheme.onSecondaryContainer,
      ),
      EstadoPublicacion.eliminada => (
        theme.colorScheme.errorContainer,
        theme.colorScheme.onErrorContainer,
      ),
      _ => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado.etiqueta,
        style: theme.textTheme.labelSmall?.copyWith(
          color: texto,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
