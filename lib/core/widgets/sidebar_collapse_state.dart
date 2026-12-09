import 'package:flutter/foundation.dart';

/// Estado en memoria de las secciones colapsadas del sidebar.
///
/// Se comparte entre pantallas para que la preferencia no se pierda al
/// navegar entre módulos. La clave es el título de la sección.
class SidebarCollapseState {
  const SidebarCollapseState._();

  static final ValueNotifier<Set<String>> colapsadas =
      ValueNotifier<Set<String>>(<String>{});

  static bool estaColapsada(String titulo) => colapsadas.value.contains(titulo);

  static void alternar(String titulo) {
    final siguiente = Set<String>.from(colapsadas.value);

    if (!siguiente.remove(titulo)) {
      siguiente.add(titulo);
    }

    colapsadas.value = siguiente;
  }

  static void reset() {
    colapsadas.value = <String>{};
  }
}
