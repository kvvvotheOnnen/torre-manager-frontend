# 2026-12-10 - Merge acotado de reportes a dev (frontend)

## Contexto

Integración del módulo de reportes diarios a `dev` para validación en staging, con rollback preparado.

## Alcance

- Se creó `integration/reportes-dev-2026-12-09` desde `dev` y se hizo cherry-pick únicamente de los commits de reportes (`1c0e548..feature/koke/reportes/2026-12-10`, 5 commits).
- No se incluyó el trabajo no liberado de Martin (visitas pasadas, PDF de operaciones, marketplace).
- Se agregó la dependencia `printing` (usada por la pantalla de reportes para compartir PDFs), que la rama original obtenía indirectamente de commits ajenos al módulo. `flutter pub get` actualizó `pubspec.lock` y los registrantes de plugins.
- Se mergeó a `dev` con `--no-ff`.

## Referencias

- `dev` pre-merge: `7b05fa0131b40ad1f35de9b61ec85eda7fd87ab3`
- Merge en `dev`: `756b4363605f01e1b3b303791e9147b6f5bfcc96`
- Rama de respaldo local: `backup/dev-pre-reportes-2026-12-09`
- Rama de integración local: `integration/reportes-dev-2026-12-09`

## Verificación

- `flutter test test/features/reportes`: 4 pruebas aprobadas.
- `flutter analyze` sobre feature, router, config, main y tests: sin issues.
- `flutter build web --release`: build exitoso.
- Diff `dev..integration` acotado a reportes y su dependencia `printing`.

## Rollback

- Código: `git revert -m 1 756b4363605f01e1b3b303791e9147b6f5bfcc96` sobre `dev` y push.
- El deploy de staging reconstruye la web desde `dev` y la sincroniza, por lo que el revert restaura la versión anterior.

## Pendientes

- Push de `dev` (manual) para disparar el deploy de staging.
- Validar la pantalla de reportes y el flujo de vista previa/descarga en staging.
