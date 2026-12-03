# 2026-12-02 - Rediseño visual del wizard de creación de proyecto

- Fecha: 2026-12-02
- Branch: feature/koke/rediseno-creacion-proyecto/2026-12-02
- Contexto: el wizard de creación de proyecto seguía viéndose como una pantalla Material plana y los formularios ocupaban todo el ancho disponible. Se aplicó el plan de rediseño para alinearlo con el wizard de registro de residente.

## Cambios realizados

- Se reemplazó el shell por `AppBackground`, `SafeArea`, `BrandMark`, `WizardStepMap`, `GlassCard` y una barra de navegación integrada.
- Se limitó el contenido a un ancho máximo de 780 px centrado, igual que el wizard de registro, para que los inputs dejen de estirarse en escritorio.
- Se reemplazaron las listas planas por `AppScrollView` en todos los pasos, con scrollbar, cierre de teclado al arrastrar y espaciado inferior seguro.
- Se agregó un encabezado propio con marca y acción de salida.
- Se cambiaron las opciones de tipo de condominio por tarjetas seleccionables con icono y estado.
- Se incorporaron acciones de teclado (`next`, `done`, `search`), cierre de foco antes de modales y al cambiar de paso.
- Se agregaron haptics en navegación, selección, altas/bajas, toggles y errores.
- Se envolvió la pantalla en `AppTitle` para actualizar el título del navegador.
- No se modificaron validaciones, estado, eventos, BLoC, llamadas al backend ni el orden de los pasos.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 174 tests aprobados.
- `flutter build web --release --dart-define=API_BASE_URL=https://dev.torremanager.online --base-href /`: build correcto.
- `dart format` aplicado a la pantalla modificada.
- `git diff --check`: sin errores.

## Pendientes

- Revisión visual manual en móvil y escritorio; si hace falta, reducir aún más el ancho del formulario.
- Push manual de la rama.
