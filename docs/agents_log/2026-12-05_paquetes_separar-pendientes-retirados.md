# 2026-12-05 · Paquetería · Separar pendientes y retirados

- **Fecha:** 2026-12-05
- **Branch:** `feature/Namish017/s3-imagenes/2026-12-03`
- **Módulo:** Paquetería

## Contexto

En la vista de gestión de paquetería y en “Mis paquetes” los paquetes pendientes y retirados se mostraban mezclados en una sola grilla. Se solicitó separarlos para mejorar la organización.

## Cambios

- Nuevo widget compartido `selector_estado_paquete.dart`:
  - Enum `EstadoPaqueteVista { pendientes, retirados }`.
  - Selector con dos botones e iconos; solo Pendientes muestra contador.
  - El botón activo usa `FilledButton.tonalIcon`; el inactivo, `OutlinedButton.icon`.
- `paqueteria_gestion_screen.dart`:
  - La vista inicia en `Pendientes`.
  - La grilla muestra solo los paquetes de la vista activa.
  - La búsqueda filtra dentro de la vista activa.
  - Contador de pendientes visible sobre la grilla; Retirados no muestra contador.
  - Empty states específicos: “No hay paquetes pendientes.” y “No hay paquetes retirados.”.
  - Al retirar un paquete, deja la vista de pendientes y aparece en retirados.
- `mis_paquetes_screen.dart`:
  - Mismo selector y comportamiento para propietario/residente.
  - Empty states: “No tienes paquetes pendientes.” y “No tienes paquetes retirados.”.
- No se modificó el BLoC: se reutilizan los getters existentes `state.pendientes` y `state.retirados`.
- No se modificó el backend.

## Decisiones

- Se usaron botones tipo pestaña; solo Pendientes muestra contador, porque concentra la operación diaria.
- La vista por defecto es Pendientes porque concentra las acciones operativas.
- El contador de pendientes refleja el total, no el resultado de la búsqueda.
- La búsqueda se conserva al cambiar de pestaña y se aplica a la vista activa.

## Ajuste posterior

Se quitó el contador de Retirados a pedido del usuario. El selector ya no recibe el total de retirados y solo Pendientes muestra `Badge.count`; se actualizaron ambas pantallas y el test del widget.

## Verificación

- `dart format` sobre los cuatro archivos: 0 cambios.
- `flutter analyze lib/features/paqueteria test/features/paqueteria`: **No issues found!** (6.5 s).
- `flutter test test/features/paqueteria`: **5 pruebas aprobadas**.
- Test nuevo: `test/features/paqueteria/selector_estado_paquete_test.dart`.
- `git diff --check`: solo avisos preexistentes de CRLF.
- Sin commit ni push.

## Pendientes

- Validación visual en la app real, en escritorio y móvil.
- Confirmar el comportamiento al retirar un paquete con la pestaña Pendientes abierta.
- Revisar cómo se ve el contador de pendientes con muchas unidades y con texto del sistema agrandado.
- Confirmar visualmente que Retirados no muestra contador.
