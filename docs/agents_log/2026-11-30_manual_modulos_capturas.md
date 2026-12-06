# 2026-11-30 - Manual de módulos y capturas

- **Branch:** `feature/martin/control-acceso-notificaciones/2026-11-24`
- **Repositorio:** `torre-manager-frontend`
- **Documento:** `docs/manual_roles/Manual_Modulos_Torre_Manager.docx` y `.pdf`

## Contexto

Se partió del `Manual de Vistas` entregado como referencia y se completó el
documento con capturas reales de la aplicación para residente, propietario,
conserje, administrador y superadministrador. El objetivo fue cubrir todas las
pantallas funcionales y dejar al final, agrupados, los módulos que todavía
muestran la pantalla de aviso "Próximamente".

## Cambios realizados

- Se incorporaron las vistas de los módulos que antes eran placeholders:
  reserva de espacios comunes, gastos comunes, control de acceso y alertas y
  noticias.
- Se agregaron las ventanas complementarias de administración y superadmin:
  gestión de residentes, servicios, marketplace, IA, proyectos, wizard de
  creación, administradores, accesorias, infraestructura y notificaciones.
- Se capturaron los estados principales de cada módulo: listados, calendarios,
  detalles, formularios y confirmaciones, sin crear ni modificar datos.
- Se integraron cinco capturas proporcionadas por el usuario para el módulo de
  gastos comunes: métricas, configuración, historial, visor de pagos y consulta
  del residente.
- Se reemplazó una captura repetida del conserje por la pestaña de reservas
  aprobadas.
- Se redujo el anexo final a los cuatro módulos de administración que siguen
  pendientes: registro de conserjes, cambio de unidad de residente, registro de
  otros empleados y personas externas para oficios.
- Se agregó una explicación breve a cada figura del anexo para mantener el mismo
  criterio de "qué hace" y "para qué sirve" que el resto del manual.

## Decisiones de diseño

- Se mantuvo el formato de la plantilla: tamaño carta, tipografía y estilos de
  título, encabezado y pie del documento original.
- Se usó una vista por página cuando la captura requería ancho completo, y
  comparaciones por rol cuando la interfaz era equivalente.
- Las capturas de gastos comunes del administrador conservan el tema oscuro de
  las imágenes entregadas; el texto aclara que la estructura es la misma en
  tema claro.
- Los módulos incompletos se agruparon en el anexo final para no interrumpir el
  recorrido de las vistas funcionales.

## Verificación

- Documento final: **80 páginas**, **76 figuras**, **6.176 palabras** y
  **22 títulos de nivel 1** (objetivo, resumen, vistas 1-19 y anexo A).
- Índice actualizado con Word: Vista 16 en la página 54, Vista 17 en la 62,
  Vista 18 en la 67, Vista 19 en la 73 y Anexo A en la 77.
- Revisión visual de las páginas de reservas, gastos comunes, control de acceso,
  alertas y anexo: sin desbordes ni imágenes faltantes.
- Exportación a PDF generada correctamente desde el documento de Word.

## Pendientes

- Reemplazar los nombres de la portada (`[Completar]`).
- Revisión final del documento por parte del usuario.
