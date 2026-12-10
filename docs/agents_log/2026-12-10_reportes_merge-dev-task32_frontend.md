# 2026-12-10 · Reportes · Merge de la task 32 a dev (frontend)

- **Rama origen:** `feature/koke/metricas-reporte-pagos-gc/2026-12-10`
- **Rama destino:** `dev`
- **Respaldo:** `backup/dev-pre-metricas-reporte-pagos-2026-12-10` (dev antes del merge)

## Contexto
Integración de la task 32:
- métricas estandarizadas en el PDF de pagos de gastos comunes;
- un mes cerrado se recupera desde el PDF guardado y el mes en curso es vista previa parcial;
- comando de PDF de prueba.

## Cambios
- Merge `--no-ff` sin conflictos: dev no había avanzado desde la creación de la rama. No hay migraciones nuevas.

## Verificación
- flutter analyze: sin issues.
- flutter test: 336 tests OK.

## Pendientes
- Push manual de `dev` (lo hace el usuario). Tras desplegar en staging, "Descargar reporte" de octubre 2026 en Vanguardia Center entrega el PDF de prueba ya subido a S3.
