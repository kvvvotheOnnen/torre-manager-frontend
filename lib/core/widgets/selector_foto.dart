import 'dart:typed_data';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';

/// Selector visual de una imagen con vista previa.
///
/// Muestra la imagen seleccionada, ya sea en memoria o por URL, y permite
/// cambiarla tocando el recuadro o el botón "Cambiar". Es genérico para poder
/// reutilizarlo en paquetería, marketplace y otros formularios.
class SelectorFoto extends StatelessWidget {
  const SelectorFoto({
    super.key,
    this.bytes,
    this.url,
    this.altura = 300,
    this.ajuste = BoxFit.cover,
    this.fondoDesenfocado = false,
    this.textoVacio = 'Agregar foto (opcional)',
    this.textoError = 'No se pudo mostrar la imagen.',
    this.habilitado = true,
    required this.onSeleccionar,
    this.onQuitar,
  }) : assert(altura > 0, 'La altura debe ser mayor que cero.');

  /// Imagen seleccionada localmente. Tiene prioridad sobre [url].
  final Uint8List? bytes;

  /// URL de una imagen existente, por ejemplo al editar una publicación.
  final String? url;

  /// Alto del recuadro de vista previa.
  final double altura;

  /// Ajuste de la imagen dentro del recuadro.
  ///
  /// Por defecto recorta para llenar el espacio (`cover`). Para folletos o
  /// imágenes que no se deben recortar se puede usar `contain`.
  final BoxFit ajuste;

  /// Muestra una copia desenfocada de la imagen como fondo cuando el ajuste
  /// deja franjas vacías, por ejemplo con `BoxFit.contain`.
  final bool fondoDesenfocado;

  /// Texto que se muestra cuando todavía no hay imagen.
  final String textoVacio;

  /// Texto que se muestra si la imagen no se puede decodificar o cargar.
  final String textoError;

  /// Permite deshabilitar la selección mientras se procesa una imagen.
  final bool habilitado;

  final VoidCallback onSeleccionar;
  final VoidCallback? onQuitar;

  bool get _tieneImagen =>
      (bytes != null && bytes!.isNotEmpty) || (url != null && url!.isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      enabled: habilitado,
      label: _tieneImagen ? 'Foto seleccionada' : textoVacio,
      child: ClipRRect(
        borderRadius: AppRadii.smAll,
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest,
          child: InkWell(
            onTap: habilitado ? onSeleccionar : null,
            child: Container(
              height: altura,
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: AppRadii.smAll,
              ),
              child: _tieneImagen ? _conImagen(theme) : _vacio(theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _vacio(ThemeData theme) {
    final color = habilitado ? theme.colorScheme.primary : theme.disabledColor;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 44, color: color),
          const SizedBox(height: 8),
          Text(
            textoVacio,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: habilitado ? null : theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _conImagen(ThemeData theme) {
    final imagen = _imagen(theme);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (fondoDesenfocado) ...[
          _fondoDesenfocado(theme),
          const ColoredBox(color: Color(0x73000000)),
          Padding(padding: const EdgeInsets.all(12), child: imagen),
        ] else
          imagen,
        Positioned(
          left: 8,
          right: 8,
          bottom: 8,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: habilitado ? onSeleccionar : null,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Cambiar'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: theme.textTheme.labelMedium,
                  ),
                ),
              ),
              if (onQuitar != null) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: habilitado ? onQuitar : null,
                  tooltip: 'Quitar foto',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  style: IconButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    maximumSize: const Size(44, 44),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _fondoDesenfocado(ThemeData theme) {
    return ClipRect(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: _fuenteImagen(theme: theme, ajuste: BoxFit.cover, esFondo: true),
      ),
    );
  }

  Widget _imagen(ThemeData theme) {
    return _fuenteImagen(theme: theme, ajuste: ajuste);
  }

  Widget _fuenteImagen({
    required ThemeData theme,
    required BoxFit ajuste,
    bool esFondo = false,
  }) {
    final bytesActuales = bytes;
    if (bytesActuales != null && bytesActuales.isNotEmpty) {
      return Image.memory(
        bytesActuales,
        fit: ajuste,
        gaplessPlayback: true,
        excludeFromSemantics: esFondo,
        errorBuilder: (_, _, _) =>
            esFondo ? const SizedBox.shrink() : _error(theme),
      );
    }

    return Image.network(
      url!,
      fit: ajuste,
      excludeFromSemantics: esFondo,
      errorBuilder: (_, _, _) =>
          esFondo ? const SizedBox.shrink() : _error(theme),
    );
  }

  Widget _error(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          textoError,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ),
    );
  }
}
