import 'package:flutter/material.dart';

/// Campo de texto con búsqueda y selección de una unidad.
///
/// Muestra un overlay con las coincidencias mientras se escribe. Es genérico
/// para poder reutilizarlo con entidades distintas de paquetería y control de
/// acceso.
class BuscadorUnidad<T> extends StatefulWidget {
  const BuscadorUnidad({
    super.key,
    required this.items,
    required this.seleccionado,
    required this.onSeleccionado,
    required this.etiqueta,
    required this.label,
    this.hint = 'Toca para ver la lista o escribe para buscar',
    this.textoBusqueda,
    this.subtitulo,
    this.validator,
    this.emptyMessage = 'Sin coincidencias',
    this.loadingMessage = 'Cargando unidades...',
    this.contadorSuffix = 'unidades cargadas',
    this.mostrarContador = true,
  });

  final List<T> items;
  final T? seleccionado;
  final ValueChanged<T?> onSeleccionado;
  final String Function(T item) etiqueta;
  final String Function(T item)? textoBusqueda;
  final String? Function(T item)? subtitulo;
  final String label;
  final String hint;
  final String? Function(T? seleccionado)? validator;
  final String emptyMessage;
  final String loadingMessage;
  final String contadorSuffix;
  final bool mostrarContador;

  @override
  State<BuscadorUnidad<T>> createState() => _BuscadorUnidadState<T>();
}

class _BuscadorUnidadState<T> extends State<BuscadorUnidad<T>> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final TextEditingController _controller = TextEditingController();
  OverlayEntry? _overlayEntry;
  T? _seleccionado;

  @override
  void initState() {
    super.initState();
    _seleccionado = widget.seleccionado;
    _sincronizarTexto();
  }

  @override
  void didUpdateWidget(covariant BuscadorUnidad<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.seleccionado != oldWidget.seleccionado) {
      _seleccionado = widget.seleccionado;
      _sincronizarTexto();
    }
    if (widget.items != oldWidget.items && _overlayEntry != null) {
      _actualizarOverlay();
    }
  }

  @override
  void dispose() {
    _ocultarOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _sincronizarTexto() {
    final seleccionado = _seleccionado;
    if (seleccionado == null) {
      _controller.clear();
    } else {
      _controller.text = widget.etiqueta(seleccionado);
    }
  }

  List<T> _filtradas(String query) {
    final terminos = query
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .where((termino) => termino.isNotEmpty)
        .toList(growable: false);

    if (terminos.isEmpty) return widget.items;

    return widget.items
        .where((item) {
          final texto =
              (widget.textoBusqueda?.call(item) ?? widget.etiqueta(item))
                  .toLowerCase();
          return terminos.every(texto.contains);
        })
        .toList(growable: false);
  }

  void _seleccionar(T item) {
    setState(() => _seleccionado = item);
    _controller.text = widget.etiqueta(item);
    widget.onSeleccionado(item);
    _ocultarOverlay();
  }

  void _limpiar() {
    _controller.clear();
    setState(() => _seleccionado = null);
    widget.onSeleccionado(null);
    _ocultarOverlay();
  }

  void _mostrarOverlay() {
    if (_overlayEntry != null) return;
    final fieldWidth = _fieldKey.currentContext?.size?.width ?? 320.0;
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _ocultarOverlay,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: fieldWidth,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 56),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: _buildLista(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() {});
  }

  void _actualizarOverlay() {
    _overlayEntry?.markNeedsBuild();
  }

  void _ocultarOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildLista() {
    final filtradas = _filtradas(_controller.text);
    if (filtradas.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(10),
        child: Text(
          widget.items.isEmpty ? widget.loadingMessage : widget.emptyMessage,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: filtradas.length,
      itemBuilder: (context, index) {
        final item = filtradas[index];
        final subtitulo = widget.subtitulo?.call(item);
        return ListTile(
          dense: true,
          title: Text(widget.etiqueta(item)),
          subtitle: subtitulo == null || subtitulo.isEmpty
              ? null
              : Text(subtitulo),
          onTap: () => _seleccionar(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seleccionado = _seleccionado;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompositedTransformTarget(
          key: _fieldKey,
          link: _layerLink,
          child: TextFormField(
            controller: _controller,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: seleccionado == null
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Limpiar',
                      onPressed: _limpiar,
                    ),
            ),
            validator: (_) {
              if (widget.validator != null) {
                return widget.validator!(seleccionado);
              }
              return seleccionado == null ? 'Selecciona una unidad' : null;
            },
            onTap: _mostrarOverlay,
            onChanged: (_) {
              if (seleccionado != null) {
                setState(() => _seleccionado = null);
                widget.onSeleccionado(null);
              }
              if (_overlayEntry != null) {
                _actualizarOverlay();
              } else {
                _mostrarOverlay();
              }
            },
          ),
        ),
        if (widget.mostrarContador || widget.items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.items.isEmpty
                  ? widget.loadingMessage
                  : '${widget.items.length} ${widget.contadorSuffix}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: widget.items.isEmpty ? Colors.orange : Colors.green,
              ),
            ),
          ),
      ],
    );
  }
}
