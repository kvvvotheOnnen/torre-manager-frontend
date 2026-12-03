# 2026-12-02 - Registro de conserjes y selector multi-proyecto

- Fecha: 2026-12-02
- Branch: feature/koke/separacion-conserjes-multiproyecto/2026-12-02 (stacked sobre la rama del ajuste de capacidades del administrador)
- Contexto: el backend incorporó el registro de conserjes acotado al proyecto activo y la vinculación de conserjes existentes a otros proyectos. El frontend necesitaba la pantalla de gestión y un selector de proyecto para conserjes con más de un recinto.

## Cambios realizados

- Se creó la feature `conserjes` siguiendo la cadena DataSource → DTO → RepositoryImpl → Entidad → BLoC.
- Se agregó `RegistroConserjesScreen` con:
  - listado de conserjes del proyecto activo, incluyendo estado;
  - alta de conserje con RUT, nombre, email y contraseña temporal;
  - vinculación de una cuenta de conserje existente por email;
  - activación y desactivación de la membresía del proyecto activo.
- Se agregaron los endpoints de conserjes a `AppConfig`.
- Se agregó la ruta `/admin/modulos/registro_conserjes`, su caso en `funcion_rutas.dart` y la protección de acceso correspondiente en el router.
- Se agregó el selector de proyecto al dashboard del conserje cuando tiene más de un proyecto.
- Se agregaron pruebas de DTO y BLoC.

## Decisiones

- La pantalla usa `ShellFunciones`, por lo que la entrada del sidebar queda alineada con el catálogo del backend.
- El formulario de alta no pide contrato ni envía correo; eso corresponde a la fase de task 10.
- La vinculación a otro proyecto se hace por email y el backend decide si la cuenta es reutilizable.
- El cambio de proyecto usa el mismo `TenantBloc` y `AppProjectSelector` del dashboard de administrador.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 181 tests aprobados.
- `dart format` aplicado a los archivos modificados.

## Pendientes

- Contrato laboral y correo Resend de task 10.
- Push manual de la rama.
