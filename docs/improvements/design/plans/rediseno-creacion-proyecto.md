# Plan: Rediseño visual del wizard de creación de proyecto

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: N/A — petición directa del desarrollador. Este plan incorpora estas reglas del catálogo:
  - https://flutterpro.design/details/md/haptic-feedback
  - https://flutterpro.design/details/md/dismiss-keyboard-on-scroll
  - https://flutterpro.design/details/md/browser-tab-title
  - https://flutterpro.design/details/md/unfocus-before-modal
  - https://flutterpro.design/details/md/text-input-action
- **Needs new dependency**: none. Se usa `HapticFeedback` nativo que ya existe en la app.
- **Branch**: crear `feature/koke/rediseno-creacion-proyecto/2026-12-02` desde `main` antes de editar.

## Why

El wizard de creación de proyecto funciona, pero visualmente es una pantalla Material plana: `AppBar`, listas con padding de 16, radios y tarjetas por defecto. El wizard de registro de residente ya usa el lenguaje visual de la app: `AppBackground`, `BrandMark`, mapa de pasos, `GlassCard`, tipografía y espaciados compartidos. Este cambio lleva el mismo shell y el mismo ritmo visual al wizard de proyecto sin tocar validaciones, estado, llamadas al backend ni el orden de los pasos. Además incorpora cinco mejoras de interacción: teclado que se cierra al hacer scroll, acciones de teclado correctas, foco cerrado antes de abrir modales, título de pestaña del navegador y haptics en los momentos clave.

## Where

Todo el rediseño ocurre en:

- `lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart`
- `lib/features/superadmin/presentation/widgets/wizard_step_map.dart` (solo se importa/usa; no se modifica)

El archivo actual del wizard importa solo Material, BLoC y widgets propios:

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:1 — current
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../infraestructura/domain/entities/tipo_agrupacion.dart';
import '../../domain/entities/clasificacion_unidad.dart';
import '../../domain/entities/definicion_agrupacion.dart';
import '../../domain/entities/instalacion_extra.dart';
import '../../domain/entities/modulo_general.dart';
import '../../domain/entities/modulo_sistema.dart';
import '../../domain/entities/tipo_condominio.dart';
import '../../domain/services/generador_unidades_clasificables.dart';
import '../bloc/administradores_bloc.dart';
import '../bloc/proyecto_wizard_bloc.dart';
import '../bloc/proyecto_wizard_event.dart';
import '../bloc/proyecto_wizard_state.dart';
import '../widgets/wizard_accesorias_panel.dart';
import '../widgets/wizard_step_map.dart';
```

El `build` actual es un `Scaffold` con `AppBar` y una `Column` de altura completa:

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:457 — current
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProyectoWizardBloc, ProyectoWizardState>(
      listenWhen: (previous, current) =>
          previous.pasoActual != current.pasoActual ||
          previous.guardando != current.guardando ||
          previous.descartando != current.descartando ||
          previous.descartado != current.descartado ||
          previous.finalizado != current.finalizado ||
          previous.proyectoId != current.proyectoId ||
          previous.mensaje != current.mensaje,
      listener: (context, state) {
        if (state.finalizado) {
          Navigator.of(context).pop(true);
          return;
        }

        if (state.descartado) {
          Navigator.of(context).pop(false);
          return;
        }

        if (state.mensaje != null) {
          _snack(state.mensaje!);
          _bloc.add(const WizardMensajeConsumido());
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (_bloc.state.guardando || _bloc.state.descartando) return;
            if (_bloc.state.pasoActual > 0) {
              _bloc.add(const WizardPasoRetrocedido());
              return;
            }
            _confirmarSalida();
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Nuevo proyecto'),
              actions: [
                TextButton.icon(
                  onPressed: state.guardando || state.descartando
                      ? null
                      : _confirmarSalida,
                  icon: const Icon(Icons.logout),
                  label: const Text('Salir'),
                ),
              ],
            ),
            body: Column(
              children: [
                WizardStepMap(pasos: _pasos, pasoActual: state.pasoActual),
                const Divider(height: 1),
                Expanded(child: _construirPaso(state)),
                if (state.guardando) const LinearProgressIndicator(),
                _barraNavegacion(state),
              ],
            ),
          ),
        );
      },
    );
  }
```

La barra de navegación actual:

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:546 — current
  Widget _barraNavegacion(ProyectoWizardState state) {
    final esUltimo = state.pasoActual == 6;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            OutlinedButton.icon(
              onPressed: state.pasoActual == 0 || state.guardando
                  ? null
                  : _atras,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Atrás'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: state.guardando || state.descartando
                  ? null
                  : () => _siguiente(state),
              icon: Icon(esUltimo ? Icons.check : Icons.arrow_forward),
              label: Text(esUltimo ? 'Finalizar' : 'Siguiente'),
            ),
          ],
        ),
      ),
    );
  }
```

Los pasos actuales que se van a reemplazar son:

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:575 — current
  Widget _pasoDatos() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Datos del proyecto',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _nombreController,
          decoration: const InputDecoration(labelText: 'Nombre del proyecto'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descripcionController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Descripción (opcional)',
          ),
        ),
      ],
    );
  }
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:600 — current
  Widget _pasoTipo() {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Tipo de condominio', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        RadioGroup<TipoCondominio>(
          groupValue: _tipo,
          onChanged: _seleccionarTipo,
          child: Column(
            children: TipoCondominio.values
                .map(
                  (tipo) => RadioListTile<TipoCondominio>(
                    contentPadding: EdgeInsets.zero,
                    value: tipo,
                    title: Text(tipo.etiqueta),
                    subtitle: Text(tipo.descripcion),
                  ),
                )
                .toList(),
          ),
        ),
        if (_tipo != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Si cambias el tipo, la estructura ya guardada se reiniciará.',
              style: theme.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:636 — current
  Widget _pasoEstructura() {
    return Form(
      key: _formEstructuraKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Estructura del recinto',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'La estructura se guarda al continuar al siguiente paso.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          ..._construirSeccionesEstructura(),
          if (_tipo != null) _seccionClasificaciones(),
        ],
      ),
    );
  }
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:1378 — current
  Widget _pasoInstalaciones() {
    final theme = Theme.of(context);
    final excepciones = _instalacionesDeExcepciones();

    return Form(
      key: _formInstalacionesKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text('Instalaciones extra', style: theme.textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: _agregarInstalacion,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Añadir'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Paso opcional. Ejemplos: quincho, piscina, gimnasio.',
            style: theme.textTheme.bodySmall,
          ),
          // …resto de instalaciones y excepciones…
        ],
      ),
    );
  }
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:1501 — current
  Widget _pasoAdministradores() {
    final theme = Theme.of(context);

    return BlocBuilder<AdministradoresBloc, AdministradoresState>(
      builder: (context, adminsState) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Administradores con acceso',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Debes asignar al menos un administrador.',
              style: theme.textTheme.bodySmall,
            ),
            // …contenido existente…
          ],
        );
      },
    );
  }
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:1552 — current
  Widget _pasoModulos() {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Módulos habilitados', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Habilita al menos un módulo para finalizar.',
          style: theme.textTheme.bodySmall,
        ),
        // …resto de módulos…
      ],
    );
  }
```

Los campos que deben recibir acción de teclado están en:

- `_pasoDatos`: `_nombreController` y `_descripcionController`.
- `_seccionManzanas`: `_manzanas[index].nombre` y `_manzanas[index].cantidad`.
- `_seccionClasificaciones`: `_nuevaClasificacionController`.
- `_cardPisos`: `form.nombre`, `form.pisoDesde`, `form.pisoHasta`, `form.unidadesPorPiso`.
- `_cardUnidadExcepcion`: `unidad.identificador`, `unidad.capacidad`, `unidad.descripcion`.
- `_pasoInstalaciones`: `form.nombre`, `form.capacidad`, `form.descripcion`.
- `_DialogoAsignarUnidades`: `_busqueda`.

Los modales que deben cerrar el foco antes de abrirse son:

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:403 — current
  Future<void> _confirmarSalida() async {
    final primerPaso = await showDialog<bool>(...);
```

```dart
// lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart:914 — current
  Future<void> _abrirDialogoAsignacion(_ClasificacionForm clasificacion) async {
    final unidades = _unidadesActuales();
    // …
    final resultado = await showDialog<List<UnidadClasificable>>(...);
```

## The fix

### 1. Imports

Agregar al inicio del archivo:

```dart
import 'package:flutter/services.dart';
```

Agregar junto a los imports de `core`:

```dart
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_title.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/glass_card.dart';
```

### 2. Build shell

Reemplazar el `build` completo por esta versión. Se conserva exactamente el `listenWhen`, el `listener`, el `PopScope` y el manejo de estado; solo cambia el árbol visual.

```dart
  @override
  Widget build(BuildContext context) {
    return AppTitle(
      title: 'Nuevo proyecto',
      child: BlocConsumer<ProyectoWizardBloc, ProyectoWizardState>(
        listenWhen: (previous, current) =>
            previous.pasoActual != current.pasoActual ||
            previous.guardando != current.guardando ||
            previous.descartando != current.descartando ||
            previous.descartado != current.descartado ||
            previous.finalizado != current.finalizado ||
            previous.proyectoId != current.proyectoId ||
            previous.mensaje != current.mensaje,
        listener: (context, state) {
          if (state.finalizado) {
            Navigator.of(context).pop(true);
            return;
          }

          if (state.descartado) {
            Navigator.of(context).pop(false);
            return;
          }

          if (state.mensaje != null) {
            _snack(state.mensaje!);
            _bloc.add(const WizardMensajeConsumido());
          }
        },
        builder: (context, state) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (_bloc.state.guardando || _bloc.state.descartando) return;
              if (_bloc.state.pasoActual > 0) {
                _bloc.add(const WizardPasoRetrocedido());
                return;
              }
              _confirmarSalida();
            },
            child: Scaffold(
              body: AppBackground(
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _EncabezadoProyecto(
                              onSalir: state.guardando || state.descartando
                                  ? null
                                  : _confirmarSalida,
                            ),
                            WizardStepMap(
                              pasos: _pasos,
                              pasoActual: state.pasoActual,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Expanded(
                              child: GlassCard(
                                padding: EdgeInsets.zero,
                                glowColor: context.palette.primary,
                                child: Column(
                                  children: [
                                    if (state.guardando)
                                      const LinearProgressIndicator(),
                                    Expanded(child: _construirPaso(state)),
                                    _barraNavegacion(state),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
```

### 3. New private widgets

Agregar al final del archivo, antes de `_InstalacionForm` o al final de todas las clases privadas:

```dart
class _EncabezadoProyecto extends StatelessWidget {
  const _EncabezadoProyecto({required this.onSalir});

  final VoidCallback? onSalir;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: BrandMark(
            size: 38,
            showWordmark: true,
            subtitle: 'NUEVO PROYECTO',
          ),
        ),
        TextButton.icon(
          onPressed: onSalir,
          icon: const Icon(Icons.close_rounded, size: 18),
          label: const Text('Salir'),
        ),
      ],
    );
  }
}

class _WizardSeccion extends StatelessWidget {
  const _WizardSeccion({
    required this.titulo,
    required this.descripcion,
    required this.child,
  });

  final String titulo;
  final String descripcion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          descripcion,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: p.inkMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        child,
      ],
    );
  }
}

class _WizardOpcionCard extends StatelessWidget {
  const _WizardOpcionCard({
    required this.titulo,
    required this.icono,
    required this.seleccionado,
    required this.onTap,
    this.descripcion,
  });

  final String titulo;
  final String? descripcion;
  final IconData icono;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: AppRadii.lgAll,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: seleccionado
                ? p.accent.withValues(alpha: 0.12)
                : p.surface.withValues(alpha: p.isDark ? 0.18 : 0.8),
            borderRadius: AppRadii.lgAll,
            border: Border.all(
              color: seleccionado ? p.accent : p.border,
              width: seleccionado ? 2 : 1,
            ),
            boxShadow: seleccionado ? AppShadows.soft(p.isDark) : null,
          ),
          child: Row(
            children: [
              Icon(icono, color: seleccionado ? p.accent : p.inkMuted),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: Theme.of(context).textTheme.titleSmall),
                    if (descripcion != null)
                      Text(
                        descripcion!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (seleccionado)
                Icon(Icons.check_circle_rounded, color: p.accent, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 4. Navigation bar

Reemplazar `_barraNavegacion` por:

```dart
  Widget _barraNavegacion(ProyectoWizardState state) {
    final esUltimo = state.pasoActual == 6;
    final bloqueado = state.guardando || state.descartando;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          OutlinedButton(
            onPressed: bloqueado
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    if (state.pasoActual == 0) {
                      _confirmarSalida();
                    } else {
                      _atras();
                    }
                  },
            child: Text(state.pasoActual == 0 ? 'Salir' : 'Atrás'),
          ),
          const Spacer(),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: bloqueado
                  ? null
                  : () {
                      if (esUltimo) {
                        HapticFeedback.mediumImpact();
                      } else {
                        HapticFeedback.lightImpact();
                      }
                      _siguiente(state);
                    },
              child: state.guardando
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(esUltimo ? 'Finalizar' : 'Siguiente'),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          esUltimo
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
```

### 5. Steps

Reemplazar `_pasoDatos` por:

```dart
  Widget _pasoDatos() {
    return AppScrollView(
      children: [
        _WizardSeccion(
          titulo: 'Datos del proyecto',
          descripcion:
              'Ponle un nombre claro y, si quieres, una descripción breve.',
          child: Column(
            children: [
              TextField(
                controller: _nombreController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nombre del proyecto',
                  prefixIcon: Icon(Icons.apartment_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
```

Reemplazar `_pasoTipo` por:

```dart
  Widget _pasoTipo() {
    return AppScrollView(
      children: [
        _WizardSeccion(
          titulo: 'Tipo de condominio',
          descripcion: 'Elige la estructura base del recinto.',
          child: Column(
            children: [
              for (final tipo in TipoCondominio.values)
                _WizardOpcionCard(
                  titulo: tipo.etiqueta,
                  descripcion: tipo.descripcion,
                  icono: switch (tipo) {
                    TipoCondominio.torres => Icons.apartment_rounded,
                    TipoCondominio.casas => Icons.home_work_rounded,
                    TipoCondominio.edificio => Icons.business_rounded,
                    TipoCondominio.mixto => Icons.domain_rounded,
                  },
                  seleccionado: _tipo == tipo,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    _seleccionarTipo(tipo);
                  },
                ),
              if (_tipo != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    'Si cambias el tipo, la estructura ya guardada se reiniciará.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
```

Reemplazar solo el wrapper de `_pasoEstructura`; conserva el contenido y los validadores actuales:

```dart
  Widget _pasoEstructura() {
    return Form(
      key: _formEstructuraKey,
      child: AppScrollView(
        children: [
          _WizardSeccion(
            titulo: 'Estructura del recinto',
            descripcion:
                'La estructura se guarda al continuar al siguiente paso.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._construirSeccionesEstructura(),
                if (_tipo != null) _seccionClasificaciones(),
              ],
            ),
          ),
        ],
      ),
    );
  }
```

Reemplazar solo el wrapper de `_pasoInstalaciones`; conserva los hijos y validadores, y cambia el encabezado por `_WizardSeccion`:

```dart
  Widget _pasoInstalaciones() {
    final theme = Theme.of(context);
    final excepciones = _instalacionesDeExcepciones();

    return Form(
      key: _formInstalacionesKey,
      child: AppScrollView(
        children: [
          _WizardSeccion(
            titulo: 'Instalaciones extra',
            descripcion: 'Paso opcional. Ejemplos: quincho, piscina, gimnasio.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _agregarInstalacion,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Añadir'),
                  ),
                ),
                // Conserva aquí el bloque actual de excepciones y el
                // List.generate(_instalaciones.length, ...) sin cambios.
              ],
            ),
          ),
        ],
      ),
    );
  }
```

Reemplazar `_pasoAdministradores` por:

```dart
  Widget _pasoAdministradores() {
    return BlocBuilder<AdministradoresBloc, AdministradoresState>(
      builder: (context, adminsState) {
        return AppScrollView(
          children: [
            _WizardSeccion(
              titulo: 'Administradores con acceso',
              descripcion: 'Debes asignar al menos un administrador.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (adminsState.cargando)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: LinearProgressIndicator(),
                    ),
                  if (!adminsState.cargando &&
                      adminsState.administradores.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'No hay administradores. Crea al menos uno en el módulo '
                        '"Administradores".',
                      ),
                    ),
                  ...adminsState.administradores.map(
                    (administrador) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _adminIds.contains(administrador.id),
                      title: Text(administrador.nombre),
                      subtitle: Text(administrador.correo),
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (value == true) {
                            _adminIds.add(administrador.id);
                          } else {
                            _adminIds.remove(administrador.id);
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
```

Reemplazar `_pasoModulos` por:

```dart
  Widget _pasoModulos() {
    final theme = Theme.of(context);

    return AppScrollView(
      children: [
        _WizardSeccion(
          titulo: 'Módulos habilitados',
          descripcion: 'Habilita al menos un módulo para finalizar.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...ModuloSistema.values.map(
                (modulo) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(modulo.etiqueta),
                  subtitle: const Text('Siempre habilitado para el proyecto'),
                  value: true,
                  onChanged: null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Módulos globales', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Activa los módulos que tendrá este proyecto. Los que queden '
                'apagados se deshabilitan para el recinto.',
                style: theme.textTheme.bodySmall,
              ),
              ...ModuloGeneral.values.map(
                (modulo) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(modulo.etiqueta),
                  value: _modulosGlobales.contains(modulo),
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (value) {
                        _modulosGlobales.add(modulo);
                      } else {
                        _modulosGlobales.remove(modulo);
                      }
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
```

### 6. Keyboard actions

Agregar `textInputAction` a los campos existentes, sin cambiar validadores ni controladores:

- `_pasoDatos`: `_nombreController` → `TextInputAction.next`. La descripción es multilínea; no se toca.
- `_seccionManzanas`:
  - `_manzanas[index].nombre` → `TextInputAction.next`.
  - `_manzanas[index].cantidad` → `TextInputAction.done` y `onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus()`.
- `_seccionClasificaciones`: `_nuevaClasificacionController` → `TextInputAction.done`; conserva `onSubmitted: (_) => _agregarClasificacion()`.
- `_cardPisos`:
  - `form.nombre` → `TextInputAction.next`.
  - `form.pisoDesde` → `TextInputAction.next`.
  - `form.pisoHasta` → `TextInputAction.next`.
  - `form.unidadesPorPiso` → `TextInputAction.done` y `onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus()`.
- `_cardUnidadExcepcion`:
  - `unidad.identificador` → `TextInputAction.next`.
  - `unidad.capacidad` → `TextInputAction.next`.
  - `unidad.descripcion` → `TextInputAction.done` y `onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus()`.
- `_pasoInstalaciones`:
  - `form.nombre` → `TextInputAction.next`.
  - `form.capacidad` → `TextInputAction.next`.
  - `form.descripcion` → `TextInputAction.done` y `onFieldSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus()`.
- `_DialogoAsignarUnidades`: `_busqueda` → `TextInputAction.search` y `onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus()`.

### 7. Focus before modals and step changes

- Primera línea de `_confirmarSalida`:
  ```dart
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.mediumImpact();
  ```
- Primera línea de `_abrirDialogoAsignacion`:
  ```dart
  FocusManager.instance.primaryFocus?.unfocus();
  ```
- Primera línea de `_siguiente` y `_atras`:
  ```dart
  FocusManager.instance.primaryFocus?.unfocus();
  ```
- Primera línea de `_snack`:
  ```dart
  HapticFeedback.mediumImpact();
  ```

### 8. Haptics in the remaining actions

Agregar `HapticFeedback.selectionClick();` como primera línea de estos métodos/handlers existentes:

- `_agregarTorre`
- `_agregarManzana`
- `_agregarInstalacion`
- `_quitarInstalacion`
- `_agregarClasificacion`
- el `onPressed` que elimina una clasificación en `_cardClasificacion`
- el `onChanged` de los `CheckboxListTile` de unidad excepción
- el `onPressed` de eliminar excepción y de eliminar unidad excepción
- el `onChanged` de los `SwitchListTile` de módulos globales

No agregar haptics a acciones deshabilitadas ni a campos de texto.

## Steps

1. Crear la rama `feature/koke/rediseno-creacion-proyecto/2026-12-02` desde `main`.
2. Agregar los imports nuevos al inicio de `proyecto_wizard_screen.dart`.
3. Reemplazar el `build` completo por el de la sección 2.
4. Agregar `_EncabezadoProyecto`, `_WizardSeccion` y `_WizardOpcionCard` al final del archivo.
5. Reemplazar `_barraNavegacion` por la versión de la sección 4.
6. Reemplazar `_pasoDatos` y `_pasoTipo` completos.
7. Reemplazar los wrappers de `_pasoEstructura`, `_pasoInstalaciones`, `_pasoAdministradores` y `_pasoModulos` conservando sus hijos y validadores.
8. Agregar las acciones de teclado de la sección 6 y los `unfocus`/haptics de las secciones 7 y 8.
9. Ejecutar `dart format` sobre `lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart`.
10. Ejecutar las verificaciones de abajo.

## Check it

- `flutter analyze` exits clean.
- `flutter test` passes.
- `git diff --check` has no whitespace errors.
- `grep -c "AppTitle(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `1`.
- `grep -c "AppBackground(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `1`.
- `grep -c "GlassCard(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `1`.
- `grep -c "AppScrollView(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `6`.
- `grep -c "_WizardSeccion(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `6`.
- `grep -c "_WizardOpcionCard(" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → `1`.
- `grep -c "textInputAction:" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → al menos `10`.
- `grep -c "FocusManager.instance.primaryFocus?.unfocus()" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → al menos `4`.
- `grep -c "HapticFeedback" lib/features/superadmin/presentation/screens/proyecto_wizard_screen.dart` → al menos `8`.
- Manual: abrir Superadmin → Proyectos → Nuevo proyecto en 360px, 768px y 1280px. El encabezado, el mapa de pasos, la tarjeta y la barra de navegación deben verse alineados; el contenido debe hacer scroll; el teclado debe cerrarse al arrastrar; el título del navegador debe decir “Nuevo proyecto”.
- Manual: recorrer los 7 pasos, validar un campo requerido, abrir el diálogo de asignación de unidades y confirmar que los mensajes y el guardado siguen funcionando igual.

## Don't touch

- `ProyectoWizardBloc`, sus eventos, su estado, casos de uso, repositorios o llamadas HTTP.
- Las validaciones, los controladores, los métodos `_siguiente`, `_atras`, `_construirAgrupaciones`, `_construirInstalaciones`, `_construirClasificaciones`, `_validarExcepcionesEdificio` y el guardado por pasos.
- `WizardAccesoriasPanel`, `AccesoriasProyectoScreen`, `cantidad_accesorias_dialog.dart`, `WizardStepMap` y el wizard de registro de residente.
- `AppBackground`, `GlassCard`, `AppScrollView`, `AppTitle`, `BrandMark`, la tipografía, la paleta o los design tokens.
- No nuevas dependencias, no cambios de nombres de archivos ni de rutas.

## STOP if

- El código actual de cualquiera de los bloques citados no coincide (el archivo cambió).
- Para que el layout funcione hay que modificar validaciones, estado, eventos o llamadas al backend.
- `AppScrollView`, `GlassCard`, `AppTitle` o `BrandMark` no existen con las firmas usadas.
- Algún campo que se debe tocar no se encuentra por su método/controlador.
- Una verificación falla dos veces.

## When you're done

Cuéntale al desarrollador, en dos o tres frases, que el wizard de proyecto ahora comparte el fondo, el encabezado, el mapa de pasos, la tarjeta y la navegación del wizard de registro, y que el teclado, el foco, los haptics y el título del navegador se comportan mejor. Indícale abrir Superadmin → Proyectos → Nuevo proyecto y recorrerlo en móvil y escritorio.
