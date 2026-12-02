# 2026-12-01 — Gastos comunes: shell del módulo (task 14)

## Contexto

- **Branch:** `feature/koke/gastos-comunes/2026-12-01`
- La task 14 pide el módulo de gasto común accesible solo para
  administrador y superadministrador, con vista principal de métricas no
  disponibles y un panel lateral con Configuración del gasto común, Historial
  de cambios y Visor de pagos.
- El módulo ya existía en el catálogo backend y en el dashboard del
  administrador. Faltaba la pantalla del módulo.

## Cambios realizados

- Nueva pantalla
  `lib/features/gastos_comunes/presentation/screens/gastos_comunes_screen.dart`.
  - Reutiliza `AppShell`: sidebar en escritorio y drawer en móvil.
  - Sección “Navegación” con retorno al panel.
  - Sección “Gastos comunes” con Métricas, Configuración del gasto común,
    Historial de cambios y Visor de pagos.
  - Vista principal con “Métricas no disponibles”.
  - Secciones pendientes con estado “EN PREPARACIÓN”.
- `lib/core/router/app_router.dart`:
  - Nuevas rutas `gastosComunes` y `residenteGastos`.
  - Ruta administrativa registrada antes de la ruta genérica `:id`.
  - El guard existente restringe `/admin/modulos/gastos_comunes` a
    administrador y superadministrador.
  - La ruta de residente muestra el placeholder de “próximamente”.
- `lib/core/router/funcion_rutas.dart`: caso para la función de residente
  `/residente/gastos-comunes`.
- Test nuevo `test/features/gastos_comunes/gastos_comunes_screen_test.dart`.

## Decisiones de diseño

- La función de residente se movió a `/residente/gastos-comunes` para no
  compartir ruta con el módulo administrativo.
- No se agregó entrada en el dashboard de superadmin porque todavía no hay
  selector de proyecto para módulos administrativos.
- La navegación entre secciones es estado local de la pantalla; no se crean
  subrutas hasta que existan funcionalidades reales.

## Verificación

- `flutter analyze`: sin problemas.
- `flutter test`: 133/133 tests OK.
- Pruebas específicas del módulo y del dashboard admin: OK.

## Pendientes

- Implementar métricas, configuración, historial y visor de pagos.
- Conectar las secciones a endpoints backend con capacidades `gastos.*`.
- Push manual de la rama.
