# 2026-12-10 — Paquetería: subcategoría Historial (frontend)

- **Branch:** `feature/koke/historial-paqueteria/2026-12-10`

## Contexto

Se agrega a Paquetería la subcategoría **Historial**, que consume los endpoints nuevos del backend en `/api/admin/paqueteria/historial`. Con ella se puede:
- Listar los PDF diarios y mensuales guardados.
- Descargarlos.
- Recuperar un día o mes ya terminado.
- Generar una vista previa en PDF con los movimientos de hoy.

Solo la ven el administrador y el conserje.

## Cambios

- **Datos y dominio:**
  - Entidad `HistorialPaqueteriaGuardado` y DTO `HistorialPaqueteriaDto` (con `fromJson`).
  - `HistorialPaqueteriaRemoteDataSource`, con los PDF descargados mediante `ApiClient.getBytes`.
  - Repositorio propio (`HistorialPaqueteriaRepository`), separado del repositorio de paquetes para no tocar sus fakes existentes.
  - Cuatro casos de uso.
  - Rutas nuevas en `AppConfig`.
- **`HistorialPaqueteriaBloc`:**
  - Es global (`main.dart`) y se limpia en login y logout, junto con `PaqueteriaBloc`.
  - Su estado incluye la lista, el filtro diario/mensual, `procesando`, el mensaje y el PDF pendiente de abrir.
  - Al recuperar un día o mes, el reporte se agrega a la lista y el PDF se descarga de inmediato.
- **UI:**
  - `PaqueteriaGestionScreen` suma al panel lateral las secciones **Paquetes** e **Historial** (`ShellFunciones.extras`). Historial aparece solo si la función `paqueteria` trae la acción `historial`.
  - Nueva `HistorialPaqueteriaView` con:
    - Botón **Vista previa de hoy**, que abre el PDF parcial.
    - Botón **Recuperar un día** (selector de fecha hasta ayer) o **Recuperar un mes** (lista de meses anteriores).
    - Filtro Diarios/Mensuales y tarjetas con descarga.
  - Los PDF se abren con `Printing.sharePdf`, que en web los descarga.

## Decisiones de diseño

- **Repositorio separado:** el historial tiene su propio contrato para no ampliar `PaqueteriaRepositoryInterface`.
- **`abrirPdf` inyectable:** la vista acepta un callback `abrirPdf` para poder probarla sin el plugin de impresión.

## Verificación

- `flutter analyze`: sin issues.
- `flutter test`: todos los tests pasan. Tests nuevos en `test/features/paqueteria/historial_paqueteria_test.dart`:
  - DTO.
  - Bloc: listado y filtro, vista previa, recuperar con éxito y con error.
  - Widget: tarjetas, vista previa, descarga y filtro.

## Pendientes

- Prueba manual contra el backend de la rama homónima:
  - Entrar como admin y como conserje.
  - Confirmar que el residente no ve la sección.
