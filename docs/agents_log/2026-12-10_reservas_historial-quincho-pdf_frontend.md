# 2026-12-10 — Reservas: sección Reportes PDF del quincho (frontend)

- **Branch:** `feature/koke/historial-quincho/2026-12-10`, creada desde `feature/koke/historial-paqueteria/2026-12-10`.

## Contexto

Se agrega a Reservas (instalaciones extra) la sección **Reportes PDF**. Funciona igual que el Historial de paquetería y consume `/api/admin/reservas/historial-pdf`. Con ella se puede:
- Generar la vista previa en PDF de hoy.
- Recuperar un día o un mes pasado.
- Listar y descargar los PDF diarios y mensuales.

Solo la ven el administrador y el conserje.

## Cambios

- **Datos, dominio y bloc** en `lib/features/reservas`:
  - Entidad `HistorialQuinchoGuardado` y su DTO.
  - Datasource, repositorio propio, cuatro casos de uso y `HistorialQuinchoBloc` (global en `main.dart`, se limpia en login y logout).
  - Rutas nuevas en `AppConfig`.
- **`HistorialQuinchoView`:** misma vista que la de paquetería, con los textos del quincho (horario 00:40).
- **`reservas_secciones_sidebar.dart`:** nueva sección `reportesPdf` y parámetro opcional `puedeVerReportesPdf`, para no romper a los llamadores existentes.
- **`reservas_screen.dart`:**
  - El permiso se calcula con alguna función de `/reservas` que traiga la acción `historial`.
  - Si las funciones fallan al cargar, se usa el rol como respaldo: admin, conserje y superadmin.
  - `_cuerpoVista` muestra la vista nueva.
  - El «Historial» existente no cambia.

## Decisiones de diseño

- Se copió el patrón de paquetería en lugar de abstraerlo. Si aparece un tercer historial, conviene extraer una base común.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: todos los tests pasan. Tests nuevos:
  - `test/features/reservas/historial_quincho_test.dart`: DTO, bloc y widget.
  - Un caso del sidebar para la sección Reportes PDF.

## Pendientes

- Prueba manual contra el backend de la rama homónima:
  - Entrar como admin y como conserje.
  - Confirmar que el residente no ve la sección.

## Corrección: la sección se veía vacía

- **Síntoma:** en la prueba manual, Reservas → Reportes PDF quedaba en blanco.
- **Causa:** `HistorialQuinchoView` devolvía un `ListView`, copiado de paquetería. En `ReservasScreen` las secciones van dentro de un `AppScrollView`, que ya tiene scroll. Una lista dentro de otra recibe altura sin límite. Flutter lanza *Vertical viewport was given unbounded height* y no la dibuja.
- **Arreglo:**
  - La vista ahora devuelve un `Column`. El scroll y el padding los da la pantalla, como en las demás secciones.
  - El título pasó a `SectionHeader`.
  - La vista de paquetería no cambia: allí la altura está acotada.
- **Test de regresión:** el widget test monta la vista dentro de un `ListView` y exige que no haya excepciones. Falla con el código anterior y pasa con el arreglo.
