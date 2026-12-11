import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';

/// Avisa cuando el usuario vuelve al panel desde otra ruta.
///
/// Los módulos se abren con `context.push`, por lo que el panel queda montado
/// debajo y no vuelve a ejecutar su `initState`. Este widget escucha al router
/// y llama a [onVolver] cada vez que la ubicación regresa a [ruta] (con atrás,
/// `pop` o `go`), para refrescar los datos que pudieron cambiar en el módulo.
class RefrescarAlVolverAlPanel extends StatefulWidget {
  const RefrescarAlVolverAlPanel({
    super.key,
    required this.onVolver,
    required this.child,
    this.ruta = AppRoutes.dashboard,
  });

  final VoidCallback onVolver;
  final Widget child;
  final String ruta;

  @override
  State<RefrescarAlVolverAlPanel> createState() =>
      _RefrescarAlVolverAlPanelState();
}

class _RefrescarAlVolverAlPanelState extends State<RefrescarAlVolverAlPanel> {
  GoRouterDelegate? _delegate;
  bool _enPanel = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.maybeOf(context)?.routerDelegate;
    if (identical(delegate, _delegate)) return;
    _delegate?.removeListener(_alCambiarRuta);
    _delegate = delegate;
    if (delegate != null) {
      _enPanel = _estaEnPanel(delegate);
      delegate.addListener(_alCambiarRuta);
    }
  }

  @override
  void dispose() {
    _delegate?.removeListener(_alCambiarRuta);
    super.dispose();
  }

  /// Con `push` la `uri` de la configuración no cambia: la ruta visible es la
  /// última coincidencia de la pila.
  bool _estaEnPanel(GoRouterDelegate delegate) {
    final configuracion = delegate.currentConfiguration;
    if (configuracion.matches.isEmpty) return false;
    return configuracion.last.matchedLocation == widget.ruta;
  }

  void _alCambiarRuta() {
    final delegate = _delegate;
    if (delegate == null || !mounted) return;
    final enPanel = _estaEnPanel(delegate);
    if (enPanel && !_enPanel) {
      widget.onVolver();
    }
    _enPanel = enPanel;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
