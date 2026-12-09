# 2026-12-09 - Gastos Comunes - Historial de pagos como módulo (Frontend)

## Contexto

Se separó el historial de pagos de gasto común del residente en una pantalla propia, accesible desde el panel y la barra lateral como los demás módulos.

Rama: `feature/koke/gastos-comunes-multas/2026-12-09`

## Cambios realizados

- Nueva ruta `AppRoutes.residenteHistorialGastos` y su `GoRoute`.
- Nueva pantalla `HistorialPagosGastoComunScreen` con `ShellFunciones` y el `BoletasGastoComunBloc` global.
- Se extrajo el listado de pagos a `presentation/widgets/pagos_gasto_comun_view.dart`.
- Se retiró la sección “Pagos realizados” de `MisGastosComunesScreen` para evitar duplicación.
- `abrirFuncionDashboard` navega a la nueva ruta y el ícono `history` se mapea en `icono_funcion.dart`.
- El ítem aparece en el panel y la barra lateral porque se agregó al catálogo backend de funciones.

## Decisiones de diseño

- El historial conserva todos los movimientos del endpoint de estado de cuenta: intentos y pagos confirmados.
- La pantalla reutiliza el mismo bloc de boletas, solicitando estado de cuenta al entrar y permitiendo refrescar con gesto.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 293 pruebas aprobadas, incluyendo historial con pagos y estado vacío.

## Pendientes

- Evaluar filtros por período/estado y paginación si el historial crece.
