# 2026-12-05 - Reservas: calendario directo para propietario/residente

- Fecha: 2026-12-05
- Branch: feature/Namish017/s3-imagenes/2026-12-03
- Contexto: al entrar a "Reservar" en el módulo de espacios comunes, propietario/residente veía una tarjeta intermedia por espacio y debía tocarla para abrir el calendario. Se solicitó mostrar el calendario directamente, manteniendo "Mis reservas" como pestaña.

## Cambios realizados

- `lib/features/reservas/presentation/bloc/reservas_bloc.dart`:
  - Al terminar la carga inicial, si el usuario puede solicitar y está en la vista de espacios, se abre automáticamente el calendario del primer espacio.
  - El mismo comportamiento se aplica al refrescar cuando todavía no hay calendario y al volver a la pestaña "Reservar".
  - Se eliminó el evento `CalendarioReservaCerrado` y el parámetro `limpiarCalendario`, ya que el calendario dejó de ser una pantalla aparte.
- `lib/features/reservas/presentation/screens/reservas_screen.dart`:
  - Se eliminó el early return que reemplazaba toda la pantalla por el calendario.
  - Las pestañas "Reservar" y "Mis reservas" permanecen visibles; el calendario se muestra dentro de "Reservar".
  - La pestaña "Reservar" usa el icono `calendar_month_outlined`.
  - Se retiró el uso de `EspacioReservaCard`.
- `lib/features/reservas/presentation/widgets/calendario_reserva_view.dart`:
  - Se quitó el botón de volver a los espacios.
  - El encabezado permite cambiar de espacio con un dropdown cuando hay más de uno.
- `lib/features/reservas/presentation/widgets/espacio_reserva_card.dart`: eliminado por quedar sin referencias.
- `test/features/reservas/reservas_bloc_test.dart`:
  - Se actualizaron las expectativas de auto-apertura del calendario.
  - Se agregó un segundo espacio de prueba y un caso de cambio de espacio.

## Decisiones

- El cambio es solo de navegación/UI; no se modificaron permisos, rutas, casos de uso ni estados de reserva.
- La apertura automática se limita a usuarios con `puedeSolicitar`, que corresponde a propietario/residente. El flujo de gestión de conserje/administrador no cambia.
- Toda reserva sigue creándose en estado pendiente y requiere aprobación; no se habilitó creación directa.
- Si hay un solo espacio se muestra su nombre; si hay varios, el nombre se convierte en selector.

## Verificación

- `dart format` sobre los archivos modificados: 4 archivos formateados.
- `flutter analyze lib/features/reservas test/features/reservas`: "No issues found!".
- `flutter test test/features/reservas/reservas_bloc_test.dart`: 9 pruebas pasaron.
- No se hizo commit ni push.

## Pendientes

- Validar visualmente en la app el encabezado con varios espacios y el comportamiento en móvil.
- Confirmar que "Mis reservas" conserva su contenido al alternar pestañas con el calendario abierto.
