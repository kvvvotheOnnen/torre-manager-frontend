import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_telefono.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../domain/entities/trabajador_servicio.dart';

/// Muestra la fotografía y los datos de un servicio recomendado.
class TrabajadorServicioDetalleDialog extends StatelessWidget {
  const TrabajadorServicioDetalleDialog({
    super.key,
    required this.trabajador,
    this.onEditar,
    this.onEliminar,
  });

  final TrabajadorServicio trabajador;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  static Future<void> mostrar(
    BuildContext context, {
    required TrabajadorServicio trabajador,
    VoidCallback? onEditar,
    VoidCallback? onEliminar,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => TrabajadorServicioDetalleDialog(
        trabajador: trabajador,
        onEditar: onEditar,
        onEliminar: onEliminar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tamanoPantalla = MediaQuery.sizeOf(context);

    void ejecutar(VoidCallback accion) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) => accion());
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.xlAll),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 660,
          maxHeight: tamanoPantalla.height * 0.9,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final alturaBanner = constraints.maxWidth >= 480 ? 210.0 : 170.0;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Banner(trabajador: trabajador, altura: alturaBanner),
                  _Contenido(
                    trabajador: trabajador,
                    onEditar: onEditar == null
                        ? null
                        : () => ejecutar(onEditar!),
                    onEliminar: onEliminar == null
                        ? null
                        : () => ejecutar(onEliminar!),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.trabajador, this.onEditar, this.onEliminar});

  final TrabajadorServicio trabajador;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Encabezado(trabajador: trabajador),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columnas = constraints.maxWidth >= 420 ? 2 : 1;
              const separacion = 12.0;
              final ancho =
                  (constraints.maxWidth - separacion * (columnas - 1)) /
                  columnas;

              return Wrap(
                spacing: separacion,
                runSpacing: separacion,
                children: [
                  if (trabajador.nombreEmpresa != null)
                    SizedBox(
                      width: ancho,
                      child: _Dato(
                        icono: Icons.business_outlined,
                        etiqueta: 'Empresa',
                        valor: trabajador.nombreEmpresa!,
                      ),
                    ),
                  SizedBox(
                    width: ancho,
                    child: _Dato(
                      icono: Icons.handyman_outlined,
                      etiqueta: 'Tipo',
                      valor: trabajador.tipo.etiqueta,
                    ),
                  ),
                  SizedBox(
                    width: ancho,
                    child: _Dato(
                      icono: Icons.phone_outlined,
                      etiqueta: 'Contacto',
                      valor: formatearTelefono(trabajador.telefono),
                    ),
                  ),
                ],
              );
            },
          ),
          if (trabajador.descripcion != null) ...[
            const SizedBox(height: 22),
            Text(
              'Descripción',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              trabajador.descripcion!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: p.inkMuted,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
              if (onEditar != null)
                FilledButton.tonalIcon(
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
              if (onEliminar != null)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                  ),
                  onPressed: onEliminar,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.trabajador});

  final TrabajadorServicio trabajador;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AvatarBadge(name: trabajador.nombre, size: 58),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                trabajador.nombre,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (trabajador.nombreEmpresa != null) ...[
                const SizedBox(height: 3),
                Text(
                  trabajador.nombreEmpresa!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.inkMuted,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Chip(
                label: Text(trabajador.tipo.etiqueta),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Icon(icono, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: p.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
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

class _Banner extends StatelessWidget {
  const _Banner({required this.trabajador, required this.altura});

  final TrabajadorServicio trabajador;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Container(
      width: double.infinity,
      height: altura,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: trabajador.tieneFoto ? _conFoto(context, theme) : _sinFoto(theme),
    );
  }

  Widget _sinFoto(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 44,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            'Sin imagen',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Este servicio no tiene foto',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _conFoto(BuildContext context, ThemeData theme) {
    final fotoUrl = trabajador.fotoUrl!;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Image.network(
              fotoUrl,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
        ),
        const ColoredBox(color: Color(0x73000000)),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Image.network(
            fotoUrl,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            loadingBuilder: (context, child, progreso) {
              if (progreso == null) return child;
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            },
            errorBuilder: (context, error, stackTrace) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 36,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No se pudo cargar la imagen',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
