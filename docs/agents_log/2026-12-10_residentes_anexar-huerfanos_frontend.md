# 2026-12-10 - Anexar residentes huérfanos a unidades vacías (Frontend)

## Contexto

Nueva sección “Anexar residente” dentro del módulo de cambio de unidad de
residente. La rama de trabajo es `anexo-residentes-huerfanos`.

## Cambios realizados

- `SeccionCambioUnidad` incorpora `anexar` y el ítem de navegación
  “Anexar residente”.
- Capa de datos:
  - Entidad `ResidenteSinUnidad` y su DTO.
  - Datasource, repositorio y casos de uso para buscar huérfanos por correo y
    anexarlos.
- BLoC:
  - Estado de búsqueda de residentes (`residentesSinUnidad`,
    `cargandoResidentes`, `errorResidentes`, `busquedaResidentes`).
  - Eventos `ResidentesSinUnidadSolicitados` y `AnexarResidenteSolicitado`.
  - Refresco de unidades/candidatos y contador `anexosCompletados` tras el éxito.
  - Getter `unidadesVacias` que exige unidad sin propietario ni ocupantes.
- Pantalla:
  - Campo de correo vacío con búsqueda debounced desde 3 caracteres.
  - Sugerencias solo de huérfanos; es obligatorio seleccionar una para continuar.
  - Pregunta explícita Propietario/Arrendatario.
  - Selector de unidades vacías reutilizando el buscador existente.
  - Confirmación y limpieza del formulario tras el éxito.
- Historial: filtro “Anexos”, etiqueta/ícono y detalle del anexo.

## Decisiones de diseño

- El campo de correo no permite anexar un valor escrito libremente: el botón se
  habilita solo con una sugerencia seleccionada.
- Si el texto cambia después de seleccionar, se limpia la selección.
- Solo se muestran unidades sin propietario y sin ocupantes activos.

## Verificación

- `flutter test test/features/cambio_unidad_residente`: 16 pruebas aprobadas.
- `flutter analyze` sobre feature, config, main y tests: sin issues.
- `flutter build web --release`: build exitoso.

## Pendientes

- Validación funcional en staging luego del merge a `dev`.
- Evaluar en el futuro búsqueda por nombre/RUT si el volumen de huérfanos crece.
