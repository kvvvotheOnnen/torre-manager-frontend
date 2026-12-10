import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_title.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../infraestructura/domain/entities/tipo_agrupacion.dart';
import '../../domain/entities/administrador.dart';
import '../../domain/entities/clasificacion_unidad.dart';
import '../../domain/entities/definicion_agrupacion.dart';
import '../../domain/entities/instalacion_extra.dart';
import '../../domain/entities/modulo_general.dart';
import '../../domain/entities/modulo_sistema.dart';
import '../../domain/entities/nuevo_administrador.dart';
import '../../domain/entities/tipo_condominio.dart';
import '../../domain/services/generador_unidades_clasificables.dart';
import '../../domain/services/nombres_agrupacion.dart';
import '../bloc/administradores_bloc.dart';
import '../bloc/proyecto_wizard_bloc.dart';
import '../bloc/proyecto_wizard_event.dart';
import '../bloc/proyecto_wizard_state.dart';
import '../widgets/dialogo_anexar_administradores.dart';
import '../widgets/dialogo_nuevo_administrador.dart';
import '../widgets/wizard_accesorias_panel.dart';
import '../widgets/wizard_step_map.dart';

class ProyectoWizardScreen extends StatefulWidget {
  const ProyectoWizardScreen({super.key});

  @override
  State<ProyectoWizardScreen> createState() => _ProyectoWizardScreenState();
}

class _ProyectoWizardScreenState extends State<ProyectoWizardScreen> {
  static const _pasos = [
    'Datos',
    'Tipo',
    'Estructura',
    'Accesorias',
    'Instalaciones',
    'Administradores',
    'Módulos',
  ];

  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _formEstructuraKey = GlobalKey<FormState>();
  final _formInstalacionesKey = GlobalKey<FormState>();

  TipoCondominio? _tipo;
  final List<_AgrupacionPisosForm> _torres = [
    _AgrupacionPisosForm(nombre: 'Torre A'),
  ];
  final List<_ManzanaForm> _manzanas = [_ManzanaForm(nombre: 'Manzana 1')];
  final _AgrupacionPisosForm _edificio = _AgrupacionPisosForm(
    nombre: 'Edificio',
  );
  final List<_InstalacionForm> _instalaciones = [];
  final Set<String> _adminIds = {};
  final List<NuevoAdministrador> _administradoresNuevos = [];
  final Set<ModuloSistema> _modulos = {ModuloSistema.infraestructura};
  final Set<ModuloGeneral> _modulosGlobales = {};
  final _nuevaClasificacionController = TextEditingController();
  final List<_ClasificacionForm> _clasificaciones = [];
  static const _generadorUnidades = GeneradorUnidadesClasificables();

  late final ProyectoWizardBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<ProyectoWizardBloc>();
    _bloc.add(const WizardReiniciado());
    context.read<AdministradoresBloc>().add(const AdministradoresSolicitados());
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _nuevaClasificacionController.dispose();
    for (final clasificacion in _clasificaciones) {
      clasificacion.dispose();
    }
    for (final torre in _torres) {
      torre.dispose();
    }
    for (final manzana in _manzanas) {
      manzana.dispose();
    }
    _edificio.dispose();
    for (final instalacion in _instalaciones) {
      instalacion.dispose();
    }
    super.dispose();
  }

  void _snack(String mensaje) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
  }

  void _reiniciarEstructura() {
    for (final torre in _torres) {
      torre.dispose();
    }
    for (final manzana in _manzanas) {
      manzana.dispose();
    }
    _torres
      ..clear()
      ..add(_AgrupacionPisosForm(nombre: 'Torre A'));
    _manzanas
      ..clear()
      ..add(_ManzanaForm(nombre: 'Manzana 1'));
    _edificio
      ..nombre.text = 'Edificio'
      ..pisoDesde.text = '1'
      ..pisoHasta.text = '1'
      ..unidadesPorPiso.text = '4'
      ..limpiarExcepciones();
    for (final clasificacion in _clasificaciones) {
      clasificacion.dispose();
    }
    _clasificaciones.clear();
  }

  void _seleccionarTipo(TipoCondominio? tipo) {
    if (tipo == null || tipo == _tipo) return;

    setState(() {
      _tipo = tipo;
      _reiniciarEstructura();
    });
  }

  void _agregarTorre() {
    if (_tipo == TipoCondominio.torres) {
      final error = _primerErrorTorre();
      if (error != null) {
        HapticFeedback.mediumImpact();
        setState(() => _expandirTorre(error.form));
        _snack(error.mensaje);
        return;
      }
    }

    HapticFeedback.selectionClick();
    setState(() {
      final colapsable = _tipo == TipoCondominio.torres;
      if (colapsable) {
        for (final torre in _torres) {
          torre.expandido = false;
        }
      }
      _torres.add(
        _AgrupacionPisosForm(
          nombre: 'Torre ${_torres.length + 1}',
          expandido: colapsable,
        ),
      );
    });
  }

  void _clonarTorre(int index) {
    if (index < 0 || index >= _torres.length) return;

    final original = _torres[index];

    if (!_torreListaParaClonar(original)) {
      HapticFeedback.mediumImpact();
      setState(() => _expandirTorre(original));
      _snack(
        'Completa los datos de la torre y verifica que su nombre no esté repetido.',
      );
      return;
    }

    HapticFeedback.selectionClick();

    final clon = original.clonar(nombre: '');

    setState(() {
      for (final torre in _torres) {
        torre.expandido = false;
      }
      _torres.insert(index + 1, clon);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      clon.nombreFocus.requestFocus();
    });
  }

  bool _torreListaParaClonar(_AgrupacionPisosForm form) {
    if (form.nombre.text.trim().isEmpty) return false;
    if (!_formPisosListo(form)) return false;
    if (_nombreTorreDuplicado(form)) return false;
    return _validarExcepcionesFormulario(form) == null;
  }

  bool _nombreTorreDuplicado(_AgrupacionPisosForm form) {
    final otros = _torres
        .where((torre) => !identical(torre, form))
        .map((torre) => torre.nombre.text);

    return nombreAgrupacionDuplicado(form.nombre.text, otros);
  }

  void _agregarManzana() {
    HapticFeedback.selectionClick();
    setState(
      () => _manzanas.add(
        _ManzanaForm(nombre: 'Manzana ${_manzanas.length + 1}'),
      ),
    );
  }

  void _agregarInstalacion() {
    HapticFeedback.selectionClick();
    setState(() => _instalaciones.add(_InstalacionForm()));
  }

  void _quitarInstalacion(int index) {
    HapticFeedback.selectionClick();
    setState(() => _instalaciones.removeAt(index).dispose());
  }

  List<DefinicionAgrupacion> _construirAgrupaciones() {
    final agrupaciones = <DefinicionAgrupacion>[];
    final tipo = _tipo;

    if (tipo == null) return agrupaciones;

    if (tipo == TipoCondominio.torres || tipo == TipoCondominio.mixto) {
      for (final torre in _torres) {
        agrupaciones.add(torre.toDefinicion(TipoAgrupacion.torre));
      }
    }

    if (tipo == TipoCondominio.casas || tipo == TipoCondominio.mixto) {
      for (final manzana in _manzanas) {
        agrupaciones.add(manzana.toDefinicion());
      }
    }

    if (tipo == TipoCondominio.edificio) {
      agrupaciones.add(_edificio.toDefinicion(TipoAgrupacion.edificio));
    }

    return agrupaciones;
  }

  List<InstalacionExtra> _construirInstalaciones() {
    final manuales = _instalaciones
        .where((form) => form.nombre.text.trim().isNotEmpty)
        .map(
          (form) => InstalacionExtra(
            nombre: form.nombre.text.trim(),
            capacidad: int.tryParse(form.capacidad.text.trim()) ?? 0,
            descripcion: form.descripcion.text.trim().isEmpty
                ? null
                : form.descripcion.text.trim(),
          ),
        )
        .toList();

    return [...manuales, ..._instalacionesDeExcepciones()];
  }

  List<_AgrupacionPisosForm> _formulariosConExcepciones() {
    return switch (_tipo) {
      TipoCondominio.torres => _torres,
      TipoCondominio.edificio => [_edificio],
      _ => const [],
    };
  }

  List<InstalacionExtra> _instalacionesDeExcepciones() {
    return _formulariosConExcepciones()
        .expand(
          (form) => instalacionesDePisosExcepcion(form.toPisosExcepcion()),
        )
        .toList();
  }

  String _identificadorUnidad(String prefijo, int piso, int numero) {
    final base = prefijo.isEmpty ? '' : '$prefijo-';
    return '$base$piso${numero.toString().padLeft(2, '0')}';
  }

  String? _validarExcepcionesEstructura() {
    for (final form in _formulariosConExcepciones()) {
      final error = _validarExcepcionesFormulario(form);
      if (error != null) return error;
    }

    return null;
  }

  String? _validarExcepcionesFormulario(_AgrupacionPisosForm form) {
    final desde = int.tryParse(form.pisoDesde.text.trim());
    final hasta = int.tryParse(form.pisoHasta.text.trim());
    if (desde == null || hasta == null || hasta < desde) return null;

    final nombreAgrupacion = form.nombre.text.trim();
    final ubicacion = nombreAgrupacion.isEmpty ? '' : " de '$nombreAgrupacion'";
    final pisos = <int>{};

    for (final excepcion in form.excepciones) {
      if (excepcion.piso < desde || excepcion.piso > hasta) {
        return 'El piso ${excepcion.piso}$ubicacion está fuera del rango configurado.';
      }

      if (!pisos.add(excepcion.piso)) {
        return 'El piso ${excepcion.piso}$ubicacion está repetido en las excepciones.';
      }

      for (final unidad in excepcion.unidades) {
        if (unidad.tipo == null) {
          return 'Selecciona unidad simple o instalación extra en el piso ${excepcion.piso}$ubicacion.';
        }

        if (unidad.tipo == TipoUnidadExcepcion.simple) continue;

        final nombreInstalacion = unidad.identificador.text.trim();
        if (nombreInstalacion.isEmpty) {
          return 'Completa el nombre de la instalación del piso ${excepcion.piso}$ubicacion.';
        }

        final capacidad = int.tryParse(unidad.capacidad.text.trim());
        if (capacidad == null || capacidad < 1 || capacidad > 500) {
          return 'La capacidad de "$nombreInstalacion" debe estar entre 1 y 500.';
        }

        if (unidad.descripcion.text.trim().length > 100) {
          return 'La descripción de "$nombreInstalacion" no puede superar 100 caracteres.';
        }
      }
    }

    return null;
  }

  List<UnidadClasificable> _unidadesActuales() {
    return _generadorUnidades.paraDefiniciones(_construirAgrupaciones());
  }

  void _agregarClasificacion() {
    HapticFeedback.selectionClick();
    final nombre = _nuevaClasificacionController.text.trim();

    if (nombre.isEmpty) {
      _snack('Ingresa un nombre para la clasificación.');
      return;
    }

    if (nombre.length > 100) {
      _snack('El nombre no puede superar 100 caracteres.');
      return;
    }

    final existe = _clasificaciones.any(
      (clasificacion) =>
          clasificacion.nombre.text.trim().toLowerCase() ==
          nombre.toLowerCase(),
    );

    if (existe) {
      _snack('Ya existe una clasificación con ese nombre.');
      return;
    }

    setState(() {
      _clasificaciones.add(_ClasificacionForm(nombre: nombre));
      _nuevaClasificacionController.clear();
    });
  }

  List<ClasificacionUnidad> _construirClasificaciones() {
    final clavesValidas = _unidadesActuales().map((u) => u.clave).toSet();

    return _clasificaciones
        .where((clasificacion) => clasificacion.nombre.text.trim().isNotEmpty)
        .map(
          (clasificacion) => ClasificacionUnidad(
            nombre: clasificacion.nombre.text.trim(),
            unidades: clasificacion.unidades
                .where((unidad) => clavesValidas.contains(unidad.clave))
                .toList(),
          ),
        )
        .toList();
  }

  bool _formPisosListo(_AgrupacionPisosForm form) {
    final desde = int.tryParse(form.pisoDesde.text.trim());
    final hasta = int.tryParse(form.pisoHasta.text.trim());
    final unidades = int.tryParse(form.unidadesPorPiso.text.trim());

    return desde != null &&
        hasta != null &&
        unidades != null &&
        hasta >= desde &&
        unidades >= 1;
  }

  void _expandirTorre(_AgrupacionPisosForm form) {
    for (final torre in _torres) {
      torre.expandido = identical(torre, form);
    }
  }

  ({String mensaje, _AgrupacionPisosForm form})? _primerErrorTorre() {
    for (final form in _torres) {
      final nombre = form.nombre.text.trim();

      if (nombre.isEmpty) {
        return (mensaje: 'Ingresa el nombre de la torre.', form: form);
      }

      if (_nombreTorreDuplicado(form)) {
        return (
          mensaje: 'Ya existe una torre con el nombre "$nombre".',
          form: form,
        );
      }

      final desde = int.tryParse(form.pisoDesde.text.trim());
      final hasta = int.tryParse(form.pisoHasta.text.trim());

      if (desde == null || hasta == null) {
        return (
          mensaje: 'Completa el rango de pisos de "$nombre".',
          form: form,
        );
      }

      if (hasta < desde) {
        return (
          mensaje:
              'El piso hasta de "$nombre" debe ser mayor o igual al piso desde.',
          form: form,
        );
      }

      final unidades = int.tryParse(form.unidadesPorPiso.text.trim());

      if (unidades == null || unidades < 1) {
        return (
          mensaje: 'Indica al menos una unidad por piso en "$nombre".',
          form: form,
        );
      }

      final errorExcepciones = _validarExcepcionesFormulario(form);

      if (errorExcepciones != null) {
        return (mensaje: errorExcepciones, form: form);
      }
    }

    return null;
  }

  String _resumenTorre(_AgrupacionPisosForm form) {
    final partes = <String>[];
    final desde = form.pisoDesde.text.trim();
    final hasta = form.pisoHasta.text.trim();

    if (desde.isNotEmpty && hasta.isNotEmpty) {
      partes.add('Pisos $desde-$hasta');
    }

    final unidades = form.unidadesPorPiso.text.trim();

    if (unidades.isNotEmpty) {
      partes.add('$unidades unid./piso');
    }

    if (form.excepciones.isNotEmpty) {
      final cantidad = form.excepciones.length;
      partes.add(
        cantidad == 1
            ? '1 piso con excepción'
            : '$cantidad pisos con excepción',
      );
    }

    return partes.isEmpty ? 'Sin datos' : partes.join(' · ');
  }

  void _siguiente(ProyectoWizardState state) {
    FocusManager.instance.primaryFocus?.unfocus();
    switch (state.pasoActual) {
      case 0:
        if (_nombreController.text.trim().isEmpty) {
          _snack('Ingresa el nombre del proyecto.');
          return;
        }
        _bloc.add(
          WizardIniciado(
            nombre: _nombreController.text,
            descripcion: _descripcionController.text.trim().isEmpty
                ? null
                : _descripcionController.text,
          ),
        );
        return;
      case 1:
        if (_tipo == null) {
          _snack('Selecciona el tipo de condominio.');
          return;
        }
        _bloc.add(WizardTipoGuardado(_tipo!));
        return;
      case 2:
        if (_tipo == TipoCondominio.torres) {
          final errorTorre = _primerErrorTorre();
          if (errorTorre != null) {
            setState(() => _expandirTorre(errorTorre.form));
            _snack(errorTorre.mensaje);
            return;
          }
        }
        if (!(_formEstructuraKey.currentState?.validate() ?? false)) return;
        final errorExcepciones = _validarExcepcionesEstructura();
        if (errorExcepciones != null) {
          _snack(errorExcepciones);
          return;
        }
        final agrupaciones = _construirAgrupaciones();
        if (agrupaciones.isEmpty) {
          _snack('Debes definir al menos una agrupación.');
          return;
        }
        _bloc.add(
          WizardEstructuraGuardada(
            agrupaciones,
            clasificaciones: _construirClasificaciones(),
          ),
        );
        return;
      case 3:
        _bloc.add(const WizardPasoAvanzado());
        return;
      case 4:
        if (!(_formInstalacionesKey.currentState?.validate() ?? false)) return;
        final instalaciones = _construirInstalaciones();
        final nombres = <String>{};
        for (final instalacion in instalaciones) {
          if (!nombres.add(instalacion.nombre.toLowerCase())) {
            _snack('Hay instalaciones con nombres duplicados.');
            return;
          }
        }
        _bloc.add(WizardInstalacionesGuardadas(instalaciones));
        return;
      case 5:
        final errorAdministradores = _validarAdministradores(
          context.read<AdministradoresBloc>().state,
        );

        if (errorAdministradores != null) {
          _snack(errorAdministradores);
          return;
        }

        _bloc.add(const WizardPasoAvanzado());
        return;
      case 6:
        if (_modulos.isEmpty) {
          _snack('Habilita al menos un módulo.');
          return;
        }

        final errorAdministradores = _validarAdministradores(
          context.read<AdministradoresBloc>().state,
        );

        if (errorAdministradores != null) {
          _snack(errorAdministradores);
          return;
        }

        _bloc.add(
          WizardFinalizado(
            _modulos.toList(),
            _adminIds.toList(),
            modulosDeshabilitados: ModuloGeneral.values
                .where((modulo) => !_modulosGlobales.contains(modulo))
                .toList(),
            administradoresNuevos: List.unmodifiable(_administradoresNuevos),
          ),
        );
        return;
    }
  }

  void _atras() {
    FocusManager.instance.primaryFocus?.unfocus();
    _bloc.add(const WizardPasoRetrocedido());
  }

  Future<void> _confirmarSalida() async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();

    final primerPaso = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Salir de la creación'),
        content: const Text(
          'Se perderá todo el progreso guardado del proyecto en creación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Continuar creando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (primerPaso != true || !mounted) return;

    final segundoPaso = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar salida'),
        content: const Text(
          '¿Seguro que deseas salir sin guardar el progreso? Esta acción '
          'eliminará el proyecto en creación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Salir sin guardar'),
          ),
        ],
      ),
    );

    if (segundoPaso != true || !mounted) return;

    _bloc.add(const WizardDescartado());
  }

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
                      constraints: const BoxConstraints(maxWidth: 780),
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

  Widget _construirPaso(ProyectoWizardState state) {
    switch (state.pasoActual) {
      case 0:
        return _pasoDatos();
      case 1:
        return _pasoTipo();
      case 2:
        return _pasoEstructura();
      case 3:
        final proyectoId = state.proyectoId;
        if (proyectoId == null) return const SizedBox.shrink();
        return WizardAccesoriasPanel(proyectoId: proyectoId);
      case 4:
        return _pasoInstalaciones();
      case 5:
        return _pasoAdministradores();
      case 6:
        return _pasoModulos();
      default:
        return const SizedBox.shrink();
    }
  }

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

  Widget _pasoTipo() {
    return AppScrollView(
      children: [
        _WizardSeccion(
          titulo: 'Tipo de condominio',
          descripcion: 'Elige la estructura base del recinto.',
          child: Column(
            children: [
              for (final tipo in TipoCondominio.creables)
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

  List<Widget> _construirSeccionesEstructura() {
    switch (_tipo) {
      case TipoCondominio.torres:
        return _seccionPisos(
          titulo: 'Torres / bloques',
          formularios: _torres,
          permiteExcepciones: true,
          colapsable: true,
          permitirClonar: true,
          onClonar: _clonarTorre,
          onAgregar: _agregarTorre,
          onQuitar: (index) {
            HapticFeedback.selectionClick();
            setState(() {
              final eraExpandida = _torres[index].expandido;
              _torres.removeAt(index).dispose();
              if (eraExpandida && _torres.isNotEmpty) {
                for (final torre in _torres) {
                  torre.expandido = false;
                }
                _torres.last.expandido = true;
              }
            });
          },
        );
      case TipoCondominio.casas:
        return _seccionManzanas();
      case TipoCondominio.edificio:
        return [
          _cardPisos(
            'Edificio (sin torres)',
            _edificio,
            onQuitar: null,
            permiteExcepciones: true,
            baseUnidades: 'Unidad',
          ),
        ];
      case TipoCondominio.mixto:
        return [
          ..._seccionPisos(
            titulo: 'Torres / bloques',
            formularios: _torres,
            onAgregar: _agregarTorre,
            onQuitar: (index) =>
                setState(() => _torres.removeAt(index).dispose()),
          ),
          const SizedBox(height: 8),
          ..._seccionManzanas(),
        ];
      case null:
        return const [Text('Selecciona primero el tipo de condominio.')];
    }
  }

  List<Widget> _seccionPisos({
    required String titulo,
    required List<_AgrupacionPisosForm> formularios,
    bool permiteExcepciones = false,
    bool colapsable = false,
    bool permitirClonar = false,
    void Function(int)? onClonar,
    required VoidCallback onAgregar,
    required void Function(int) onQuitar,
  }) {
    return [
      Row(
        children: [
          Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          TextButton.icon(
            onPressed: onAgregar,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Agregar'),
          ),
        ],
      ),
      ...List.generate(formularios.length, (index) {
        final form = formularios[index];

        return _cardPisos(
          null,
          form,
          onQuitar: formularios.length > 1 ? () => onQuitar(index) : null,
          permiteExcepciones: permiteExcepciones,
          baseUnidades: permiteExcepciones ? form.nombre.text.trim() : null,
          expandido: colapsable ? form.expandido : null,
          resumen: colapsable ? _resumenTorre(form) : null,
          onClonar: permitirClonar && onClonar != null
              ? () => onClonar(index)
              : null,
          clonarHabilitado: permitirClonar && _torreListaParaClonar(form),
          onToggle: colapsable
              ? () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    final abrir = !form.expandido;
                    if (abrir) {
                      for (final torre in formularios) {
                        torre.expandido = false;
                      }
                    }
                    form.expandido = abrir;
                  });
                }
              : null,
        );
      }),
    ];
  }

  List<Widget> _seccionManzanas() {
    return [
      Row(
        children: [
          const Text(
            'Manzanas (casas)',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: _agregarManzana,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Agregar'),
          ),
        ],
      ),
      ...List.generate(
        _manzanas.length,
        (index) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _manzanas[index].nombre,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nombre (ej. Manzana 1)',
                          isDense: true,
                        ),
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? 'Requerido'
                            : null,
                      ),
                    ),
                    if (_manzanas.length > 1)
                      IconButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _manzanas.removeAt(index).dispose());
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _manzanas[index].cantidad,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: const InputDecoration(
                    labelText: 'Cantidad de casas',
                    isDense: true,
                  ),
                  validator: (value) =>
                      (int.tryParse(value ?? '') ?? 0) < 1 ? 'Mínimo 1' : null,
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  Widget _seccionClasificaciones() {
    final theme = Theme.of(context);
    final unidades = _unidadesActuales();
    final clavesValidas = unidades.map((unidad) => unidad.clave).toSet();
    final asignadas = <String>{
      for (final clasificacion in _clasificaciones)
        for (final unidad in clasificacion.unidades)
          if (clavesValidas.contains(unidad.clave)) unidad.clave,
    };
    final sinClasificar = unidades
        .where((unidad) => !asignadas.contains(unidad.clave))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Clasificación de unidades',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              '${unidades.length} unidades',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Text(
          'Crea clasificaciones con el nombre que decidas y asigna unidades. '
          'Las unidades sin clasificar quedan en "Estándar" y una unidad solo '
          'puede pertenecer a una clasificación.',
          style: theme.textTheme.bodySmall,
        ),
        if (unidades.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Registra unidades por piso para habilitar la clasificación.',
            ),
          )
        else ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nuevaClasificacionController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nueva clasificación',
                    hintText: 'Ej. Unidad grande',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _agregarClasificacion(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _agregarClasificacion,
                child: const Text('Crear'),
              ),
            ],
          ),
          ..._clasificaciones.map(
            (clasificacion) => _cardClasificacion(clasificacion, clavesValidas),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              sinClasificar == 1
                  ? '1 unidad quedará como Estándar.'
                  : '$sinClasificar unidades quedarán como Estándar.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ],
    );
  }

  Widget _cardClasificacion(
    _ClasificacionForm clasificacion,
    Set<String> clavesValidas,
  ) {
    final visibles = clasificacion.unidades
        .where((unidad) => clavesValidas.contains(unidad.clave))
        .length;

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        title: Text(
          clasificacion.nombre.text.trim(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          visibles == 1 ? '1 unidad asignada' : '$visibles unidades asignadas',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: () => _abrirDialogoAsignacion(clasificacion),
              icon: const Icon(Icons.playlist_add_check, size: 18),
              label: const Text('Asignar unidades'),
            ),
            IconButton(
              tooltip: 'Eliminar clasificación',
              onPressed: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _clasificaciones.remove(clasificacion);
                  clasificacion.dispose();
                });
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirDialogoAsignacion(_ClasificacionForm clasificacion) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final unidades = _unidadesActuales();
    final clavesValidas = unidades.map((unidad) => unidad.clave).toSet();
    final clavesOtras = <String>{
      for (final otra in _clasificaciones)
        if (!identical(otra, clasificacion))
          for (final unidad in otra.unidades)
            if (clavesValidas.contains(unidad.clave)) unidad.clave,
    };
    final disponibles = unidades
        .where((unidad) => !clavesOtras.contains(unidad.clave))
        .toList();
    final seleccionadas = clasificacion.unidades
        .where((unidad) => clavesValidas.contains(unidad.clave))
        .toList();
    final mostrarAgrupacion =
        disponibles.map((unidad) => unidad.agrupacion).toSet().length > 1;

    final resultado = await showDialog<List<UnidadClasificable>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogoAsignarUnidades(
        titulo: clasificacion.nombre.text.trim(),
        unidades: disponibles,
        seleccionadas: seleccionadas,
        mostrarAgrupacion: mostrarAgrupacion,
      ),
    );

    if (resultado == null || !mounted) return;

    setState(() {
      clasificacion.unidades
        ..clear()
        ..addAll(resultado);
    });
  }

  Widget _cardPisos(
    String? titulo,
    _AgrupacionPisosForm form, {
    VoidCallback? onQuitar,
    bool permiteExcepciones = false,
    String? baseUnidades,
    bool? expandido,
    String? resumen,
    VoidCallback? onClonar,
    bool clonarHabilitado = false,
    VoidCallback? onToggle,
  }) {
    final colapsable = onToggle != null;
    final abierto = !colapsable || (expandido ?? true);
    final nombre = form.nombre.text.trim();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (colapsable)
            InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    Icon(abierto ? Icons.expand_less : Icons.expand_more),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombre.isEmpty ? 'Torre sin nombre' : nombre,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (!abierto && resumen != null)
                            Text(
                              resumen,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (onQuitar != null)
                      IconButton(
                        tooltip: 'Eliminar torre',
                        onPressed: onQuitar,
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ),
            ),
          if (abierto)
            Padding(
              padding: EdgeInsets.fromLTRB(12, colapsable ? 0 : 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (titulo != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        titulo,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: form.nombre,
                          focusNode: form.nombreFocus,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nombre (ej. Torre A)',
                            isDense: true,
                          ),
                          validator: (value) => (value?.trim().isEmpty ?? true)
                              ? 'Requerido'
                              : null,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      if (onQuitar != null && !colapsable)
                        IconButton(
                          onPressed: onQuitar,
                          icon: const Icon(Icons.delete_outline),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: form.pisoDesde,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Piso desde',
                            isDense: true,
                          ),
                          validator: (value) =>
                              int.tryParse(value ?? '') == null
                              ? 'Inválido'
                              : null,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: form.pisoHasta,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Piso hasta',
                            isDense: true,
                          ),
                          validator: (value) =>
                              int.tryParse(value ?? '') == null
                              ? 'Inválido'
                              : null,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: form.unidadesPorPiso,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          decoration: const InputDecoration(
                            labelText: 'Unid./piso',
                            isDense: true,
                          ),
                          validator: (value) =>
                              (int.tryParse(value ?? '') ?? 0) < 1
                              ? 'Mín. 1'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  if (permiteExcepciones)
                    _seccionExcepciones(
                      form,
                      baseUnidades ?? form.nombre.text.trim(),
                    ),
                  if (onClonar != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: clonarHabilitado ? onClonar : null,
                      icon: const Icon(Icons.content_copy, size: 18),
                      label: const Text('Clonar torre'),
                    ),
                    if (!clonarHabilitado)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Completa los datos de la torre y verifica que su '
                          'nombre no esté repetido para habilitar la clonación.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _seccionExcepciones(_AgrupacionPisosForm form, String baseUnidades) {
    if (!_formPisosListo(form)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 24),
          const Text(
            'Pisos con excepción',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Completa piso desde, piso hasta y unidades por piso para '
              'habilitar esta sección.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      );
    }

    final desde = int.tryParse(form.pisoDesde.text.trim());
    final hasta = int.tryParse(form.pisoHasta.text.trim());
    final disponibles = <int>[];

    if (desde != null && hasta != null && hasta >= desde) {
      for (var piso = desde; piso <= hasta; piso++) {
        if (!form.excepciones.any((excepcion) => excepcion.piso == piso)) {
          disponibles.add(piso);
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pisos con excepción',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DropdownButton<int>(
              value: null,
              hint: const Text('Añadir piso'),
              items: disponibles
                  .map(
                    (piso) => DropdownMenuItem<int>(
                      value: piso,
                      child: Text('Piso $piso'),
                    ),
                  )
                  .toList(),
              onChanged: disponibles.isEmpty
                  ? null
                  : (piso) {
                      if (piso == null) return;
                      HapticFeedback.selectionClick();
                      setState(
                        () => form.excepciones.add(_PisoExcepcionForm(piso)),
                      );
                    },
            ),
          ],
        ),
        Text(
          'Las unidades de estos pisos se crean manualmente y respetan la '
          'numeración del piso. Un piso con excepción puede quedar vacío: '
          'nace sin unidades y salta la generación automática.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (form.excepciones.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Sin pisos con excepción.'),
          ),
        ...form.excepciones.map(
          (excepcion) => _cardPisoExcepcion(form, excepcion, baseUnidades),
        ),
      ],
    );
  }

  Widget _cardPisoExcepcion(
    _AgrupacionPisosForm form,
    _PisoExcepcionForm excepcion,
    String baseUnidades,
  ) {
    return Card(
      key: ObjectKey(excepcion),
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () =>
                setState(() => excepcion.expandido = !excepcion.expandido),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  Icon(
                    excepcion.expandido ? Icons.expand_less : Icons.expand_more,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Piso ${excepcion.piso}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          excepcion.resumen,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quitar piso con excepción',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        form.excepciones.remove(excepcion);
                        excepcion.dispose();
                      });
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
          if (excepcion.expandido)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (excepcion.unidades.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 4, bottom: 4),
                      child: Text(
                        'Piso vacío: sin unidades ni instalaciones. Agrega una '
                        'unidad si quieres usar este piso.',
                      ),
                    ),
                  ..._cardsUnidadesExcepcion(excepcion, baseUnidades),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(
                          () => excepcion.unidades.add(_UnidadExcepcionForm()),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Agregar unidad'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _cardsUnidadesExcepcion(
    _PisoExcepcionForm excepcion,
    String baseUnidades,
  ) {
    var secuenciaSimple = 0;
    final cards = <Widget>[];

    for (var index = 0; index < excepcion.unidades.length; index++) {
      final unidad = excepcion.unidades[index];

      if (unidad.tipo == TipoUnidadExcepcion.simple) {
        secuenciaSimple++;
      }

      cards.add(
        _cardUnidadExcepcion(excepcion, index, secuenciaSimple, baseUnidades),
      );
    }

    return cards;
  }

  Widget _cardUnidadExcepcion(
    _PisoExcepcionForm excepcion,
    int index,
    int secuenciaSimple,
    String baseUnidades,
  ) {
    final unidad = excepcion.unidades[index];
    final esInstalacion = unidad.tipo == TipoUnidadExcepcion.instalacionExtra;
    final esSimple = unidad.tipo == TipoUnidadExcepcion.simple;
    // Unidades excepcionales usan la base de su agrupación: "Torre A-201"
    // para torres y "Unidad-201" para el edificio.
    final identificadorSugerido = _identificadorUnidad(
      baseUnidades,
      excepcion.piso,
      secuenciaSimple,
    );

    return Card(
      key: ObjectKey(unidad),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    esInstalacion
                        ? 'Instalación extra'
                        : esSimple
                        ? 'Unidad simple'
                        : 'Unidad ${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar unidad',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(
                      () => excepcion.unidades.removeAt(index).dispose(),
                    );
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 4),
            FormField<TipoUnidadExcepcion>(
              initialValue: unidad.tipo,
              validator: (value) =>
                  value == null ? 'Selecciona una opción' : null,
              builder: (field) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('Unidad simple'),
                      value: esSimple,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          unidad.tipo = (value ?? false)
                              ? TipoUnidadExcepcion.simple
                              : null;
                          field.didChange(unidad.tipo);
                        });
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: const Text('Instalación extra'),
                      value: esInstalacion,
                      onChanged: (value) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          unidad.tipo = (value ?? false)
                              ? TipoUnidadExcepcion.instalacionExtra
                              : null;
                          field.didChange(unidad.tipo);
                        });
                      },
                    ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, top: 4),
                        child: Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (esSimple)
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Identificador asignado',
                  isDense: true,
                ),
                child: Text(identificadorSugerido),
              ),
            if (esInstalacion) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: unidad.identificador,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la instalación',
                  isDense: true,
                ),
                validator: (value) =>
                    (value?.trim().isEmpty ?? true) ? 'Requerido' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: unidad.capacidad,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Capacidad (1-500)',
                  isDense: true,
                ),
                validator: (value) {
                  final texto = value?.trim() ?? '';
                  if (texto.isEmpty) return 'Ingresa la capacidad';
                  final capacidad = int.tryParse(texto);
                  if (capacidad == null) return 'Debe ser un número';
                  if (capacidad < 1 || capacidad > 500) return 'Entre 1 y 500';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: unidad.descripcion,
                maxLength: 100,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  isDense: true,
                  counterText: '',
                ),
                validator: (value) => (value?.trim().length ?? 0) > 100
                    ? 'Máximo 100 caracteres'
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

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
                if (excepciones.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Instalaciones desde pisos con excepción',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Se guardan automáticamente al continuar. Para modificarlas, '
                    'vuelve al paso de estructura.',
                    style: theme.textTheme.bodySmall,
                  ),
                  ...excepciones.map(
                    (instalacion) => Card(
                      margin: const EdgeInsets.only(top: AppSpacing.sm),
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.lock_outline, size: 18),
                        title: Text(instalacion.nombre),
                        subtitle: Text(
                          'Capacidad ${instalacion.capacidad}'
                          '${instalacion.descripcion != null ? ' · ${instalacion.descripcion}' : ''}',
                        ),
                      ),
                    ),
                  ),
                ],
                ...List.generate(_instalaciones.length, (index) {
                  final form = _instalaciones[index];
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: form.nombre,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Nombre (ej. Quincho)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: TextFormField(
                                controller: form.capacidad,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Capacidad (1-500)',
                                  isDense: true,
                                ),
                                validator: (value) {
                                  final texto = value?.trim() ?? '';
                                  if (texto.isEmpty) {
                                    return form.nombre.text.trim().isNotEmpty
                                        ? 'Ingresa la capacidad'
                                        : null;
                                  }
                                  final capacidad = int.tryParse(texto);
                                  if (capacidad == null) {
                                    return 'Debe ser un número';
                                  }
                                  if (capacidad < 1 || capacidad > 500) {
                                    return 'Entre 1 y 500';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            IconButton(
                              onPressed: () => _quitarInstalacion(index),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: form.descripcion,
                          maxLength: 100,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                          decoration: const InputDecoration(
                            labelText: 'Descripción (opcional)',
                            isDense: true,
                            counterText: '',
                          ),
                          validator: (value) =>
                              (value?.trim().length ?? 0) > 100
                              ? 'Máximo 100 caracteres'
                              : null,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int get _totalAdministradores =>
      _adminIds.length + _administradoresNuevos.length;

  Future<void> _abrirNuevoAdministrador() async {
    if (_totalAdministradores >= 8) {
      _snack('El proyecto no puede tener más de 8 administradores.');
      return;
    }

    final nuevo = await showDialog<NuevoAdministrador>(
      context: context,
      builder: (_) => const DialogoNuevoAdministrador(
        modoPendiente: true,
        mostrarSelectorProyectos: false,
      ),
    );

    if (nuevo == null || !mounted) return;

    if (_totalAdministradores >= 8) {
      _snack('El proyecto no puede tener más de 8 administradores.');
      return;
    }

    final correo = nuevo.correo.trim().toLowerCase();
    final existe =
        context.read<AdministradoresBloc>().state.administradores.any(
          (admin) => admin.correo.trim().toLowerCase() == correo,
        ) ||
        _administradoresNuevos.any(
          (admin) => admin.correo.trim().toLowerCase() == correo,
        );

    if (existe) {
      _snack(
        'Ya existe un administrador con ese correo. '
        'Anexa el existente desde "Anexar administradores".',
      );
      return;
    }

    setState(() => _administradoresNuevos.add(nuevo));
  }

  Future<void> _abrirAnexarAdministradores(
    AdministradoresState adminsState,
  ) async {
    final cupos = 8 - _totalAdministradores;

    if (cupos <= 0) {
      _snack('El proyecto no puede tener más de 8 administradores.');
      return;
    }

    final candidatos = _candidatosAnexables(adminsState);

    if (candidatos.isEmpty) {
      _snack(
        'No hay administradores de otros proyectos disponibles para anexar.',
      );
      return;
    }

    final seleccionados = await showDialog<List<String>>(
      context: context,
      builder: (_) => DialogoAnexarAdministradores(
        candidatos: candidatos,
        cuposDisponibles: cupos,
      ),
    );

    if (seleccionados == null || !mounted || seleccionados.isEmpty) return;

    setState(() {
      for (final id in seleccionados.take(cupos)) {
        _adminIds.add(id);
      }
    });
  }

  List<Administrador> _candidatosAnexables(AdministradoresState adminsState) {
    final candidatos = adminsState.administradores
        .where(
          (admin) =>
              !_adminIds.contains(admin.id) && admin.proyectos.isNotEmpty,
        )
        .toList(growable: false);

    final ordenados = [...candidatos]
      ..sort((a, b) {
        final aBase =
            a.correo.trim().toLowerCase() == 'admin@torremanager.test';
        final bBase =
            b.correo.trim().toLowerCase() == 'admin@torremanager.test';

        if (aBase != bBase) return aBase ? -1 : 1;

        return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      });

    return ordenados;
  }

  String? _validarAdministradores(AdministradoresState adminsState) {
    final total = _totalAdministradores;

    if (total < 1) {
      return 'Asigna al menos un administrador.';
    }

    if (total > 8) {
      return 'El proyecto no puede tener más de 8 administradores.';
    }

    final correosNuevos = <String>{};

    for (final nuevo in _administradoresNuevos) {
      final correo = nuevo.correo.trim().toLowerCase();

      if (correo.isEmpty) {
        return 'Completa el correo de los administradores nuevos.';
      }

      if (!correosNuevos.add(correo)) {
        return 'Hay correos repetidos entre los administradores nuevos.';
      }

      final existe = adminsState.administradores.any(
        (admin) => admin.correo.trim().toLowerCase() == correo,
      );

      if (existe) {
        return 'Ya existe un administrador con el correo ${nuevo.correo}.';
      }
    }

    return null;
  }

  void _quitarAdministradorExistente(String id) {
    HapticFeedback.selectionClick();
    setState(() => _adminIds.remove(id));
  }

  void _quitarAdministradorNuevo(int index) {
    HapticFeedback.selectionClick();
    setState(() => _administradoresNuevos.removeAt(index));
  }

  Widget _pasoAdministradores() {
    return BlocBuilder<AdministradoresBloc, AdministradoresState>(
      builder: (context, adminsState) {
        final seleccionados = adminsState.administradores
            .where((admin) => _adminIds.contains(admin.id))
            .toList(growable: false);
        final total = _totalAdministradores;

        return AppScrollView(
          children: [
            _WizardSeccion(
              titulo: 'Administradores con acceso',
              descripcion:
                  'Crea o anexa entre 1 y 8 administradores. Las cuentas nuevas '
                  'se crearán al finalizar el proyecto.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (adminsState.cargando)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.md),
                      child: LinearProgressIndicator(),
                    ),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Crear administrador',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: total >= 8
                            ? null
                            : () => _abrirNuevoAdministrador(),
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 18,
                        ),
                        label: const Text('Nuevo administrador'),
                      ),
                    ],
                  ),
                  if (total >= 8)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        'Llegaste al máximo de 8 administradores.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Administradores del proyecto ($total/8)',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (seleccionados.isEmpty && _administradoresNuevos.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: Text(
                        'Aún no hay administradores. Crea uno o anexa uno '
                        'existente de otro proyecto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  for (final administrador in seleccionados)
                    Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.admin_panel_settings),
                        ),
                        title: Text(administrador.nombre),
                        subtitle: Text(
                          administrador.proyectos.isEmpty
                              ? administrador.correo
                              : '${administrador.correo} · '
                                    '${administrador.proyectos.map((proyecto) => proyecto.nombre).join(', ')}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Quitar administrador',
                          onPressed: () =>
                              _quitarAdministradorExistente(administrador.id),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ),
                    ),
                  for (
                    var index = 0;
                    index < _administradoresNuevos.length;
                    index++
                  )
                    Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_add_alt_1_rounded),
                        ),
                        title: Text(_administradoresNuevos[index].nombre),
                        subtitle: Text(
                          '${_administradoresNuevos[index].correo} · '
                          'Se creará al finalizar',
                        ),
                        trailing: IconButton(
                          tooltip: 'Quitar administrador',
                          onPressed: () => _quitarAdministradorNuevo(index),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    onPressed: total >= 8
                        ? null
                        : () => _abrirAnexarAdministradores(adminsState),
                    icon: const Icon(Icons.group_add_outlined),
                    label: const Text(
                      'Anexar administradores de otros proyectos',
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
}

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
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: p.inkMuted),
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
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: p.inkMuted),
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

class _InstalacionForm {
  _InstalacionForm() : nombre = TextEditingController();

  final TextEditingController nombre;
  final TextEditingController capacidad = TextEditingController();
  final TextEditingController descripcion = TextEditingController();

  void dispose() {
    nombre.dispose();
    capacidad.dispose();
    descripcion.dispose();
  }
}

class _AgrupacionPisosForm {
  _AgrupacionPisosForm({
    required String nombre,
    String pisoDesde = '1',
    String pisoHasta = '1',
    String unidadesPorPiso = '4',
    this.expandido = true,
  }) : nombre = TextEditingController(text: nombre),
       pisoDesde = TextEditingController(text: pisoDesde),
       pisoHasta = TextEditingController(text: pisoHasta),
       unidadesPorPiso = TextEditingController(text: unidadesPorPiso);

  final TextEditingController nombre;
  final TextEditingController pisoDesde;
  final TextEditingController pisoHasta;
  final TextEditingController unidadesPorPiso;
  final FocusNode nombreFocus = FocusNode();
  final List<_PisoExcepcionForm> excepciones = [];
  bool expandido;

  _AgrupacionPisosForm clonar({required String nombre, bool expandido = true}) {
    final clon = _AgrupacionPisosForm(
      nombre: nombre,
      pisoDesde: pisoDesde.text,
      pisoHasta: pisoHasta.text,
      unidadesPorPiso: unidadesPorPiso.text,
      expandido: expandido,
    );

    for (final excepcion in excepciones) {
      clon.excepciones.add(excepcion.clonar());
    }

    return clon;
  }

  DefinicionAgrupacion toDefinicion(TipoAgrupacion tipo) {
    return DefinicionAgrupacion(
      nombre: nombre.text.trim(),
      tipo: tipo,
      pisoDesde: int.tryParse(pisoDesde.text) ?? 1,
      pisoHasta: int.tryParse(pisoHasta.text) ?? 1,
      unidadesPorPiso: int.tryParse(unidadesPorPiso.text) ?? 1,
      pisosExcepcion: toPisosExcepcion(),
    );
  }

  List<PisoExcepcion> toPisosExcepcion() {
    return excepciones
        .map(
          (excepcion) => PisoExcepcion(
            piso: excepcion.piso,
            unidades: excepcion.unidades
                .map(
                  (unidad) => UnidadExcepcion(
                    identificador:
                        unidad.tipo == TipoUnidadExcepcion.instalacionExtra
                        ? unidad.identificador.text.trim()
                        : '',
                    tipo: unidad.tipo ?? TipoUnidadExcepcion.simple,
                    capacidad: int.tryParse(unidad.capacidad.text.trim()),
                    descripcion: unidad.descripcion.text.trim().isEmpty
                        ? null
                        : unidad.descripcion.text.trim(),
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }

  void limpiarExcepciones() {
    for (final excepcion in excepciones) {
      excepcion.dispose();
    }
    excepciones.clear();
  }

  void dispose() {
    nombre.dispose();
    nombreFocus.dispose();
    pisoDesde.dispose();
    pisoHasta.dispose();
    unidadesPorPiso.dispose();
    limpiarExcepciones();
  }
}

class _DialogoAsignarUnidades extends StatefulWidget {
  const _DialogoAsignarUnidades({
    required this.titulo,
    required this.unidades,
    required this.seleccionadas,
    required this.mostrarAgrupacion,
  });

  final String titulo;
  final List<UnidadClasificable> unidades;
  final List<UnidadClasificable> seleccionadas;
  final bool mostrarAgrupacion;

  @override
  State<_DialogoAsignarUnidades> createState() =>
      _DialogoAsignarUnidadesState();
}

class _DialogoAsignarUnidadesState extends State<_DialogoAsignarUnidades> {
  final TextEditingController _busqueda = TextEditingController();
  late final Set<String> _seleccionadas = widget.seleccionadas
      .map((unidad) => unidad.clave)
      .toSet();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  List<UnidadClasificable> get _filtradas {
    final query = _busqueda.text.trim().toLowerCase();
    if (query.isEmpty) return widget.unidades;

    return widget.unidades
        .where(
          (unidad) =>
              unidad.identificador.toLowerCase().contains(query) ||
              unidad.agrupacion.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtradas = _filtradas;

    return AlertDialog(
      title: Text('Asignar unidades · ${widget.titulo}'),
      content: SizedBox(
        width: 520,
        height: 400,
        child: Column(
          children: [
            TextField(
              controller: _busqueda,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Buscar unidad',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtradas.isEmpty
                  ? const Center(child: Text('No hay unidades disponibles.'))
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisExtent: 54,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemCount: filtradas.length,
                      itemBuilder: (context, index) {
                        final unidad = filtradas[index];
                        final seleccionada = _seleccionadas.contains(
                          unidad.clave,
                        );

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() {
                            if (seleccionada) {
                              _seleccionadas.remove(unidad.clave);
                            } else {
                              _seleccionadas.add(unidad.clave);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: seleccionada
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outlineVariant,
                                width: seleccionada ? 2 : 1,
                              ),
                              color: seleccionada
                                  ? theme.colorScheme.primary.withValues(
                                      alpha: 0.12,
                                    )
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  unidad.identificador,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (widget.mostrarAgrupacion)
                                  Text(
                                    unidad.agrupacion,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${_seleccionadas.length} seleccionadas',
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Salir sin guardar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    widget.unidades
                        .where(
                          (unidad) => _seleccionadas.contains(unidad.clave),
                        )
                        .toList(),
                  ),
                  child: const Text('Guardar cambios'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClasificacionForm {
  _ClasificacionForm({String nombre = ''})
    : nombre = TextEditingController(text: nombre);

  final TextEditingController nombre;
  final List<UnidadClasificable> unidades = [];

  void dispose() {
    nombre.dispose();
  }
}

class _PisoExcepcionForm {
  _PisoExcepcionForm(this.piso);

  final int piso;
  final List<_UnidadExcepcionForm> unidades = [];
  bool expandido = false;

  String get resumen {
    if (unidades.isEmpty) return 'Piso vacío';
    if (unidades.length == 1) return '1 unidad';
    return '${unidades.length} unidades';
  }

  _PisoExcepcionForm clonar() {
    final clon = _PisoExcepcionForm(piso)..expandido = expandido;

    for (final unidad in unidades) {
      clon.unidades.add(unidad.clonar());
    }

    return clon;
  }

  void dispose() {
    for (final unidad in unidades) {
      unidad.dispose();
    }
    unidades.clear();
  }
}

class _UnidadExcepcionForm {
  final TextEditingController identificador = TextEditingController();
  final TextEditingController capacidad = TextEditingController();
  final TextEditingController descripcion = TextEditingController();
  TipoUnidadExcepcion? tipo;

  _UnidadExcepcionForm clonar() {
    final clon = _UnidadExcepcionForm();
    clon.identificador.text = identificador.text;
    clon.capacidad.text = capacidad.text;
    clon.descripcion.text = descripcion.text;
    clon.tipo = tipo;
    return clon;
  }

  void dispose() {
    identificador.dispose();
    capacidad.dispose();
    descripcion.dispose();
  }
}

class _ManzanaForm {
  _ManzanaForm({required String nombre, String cantidad = '6'})
    : nombre = TextEditingController(text: nombre),
      cantidad = TextEditingController(text: cantidad);

  final TextEditingController nombre;
  final TextEditingController cantidad;

  DefinicionAgrupacion toDefinicion() {
    return DefinicionAgrupacion(
      nombre: nombre.text.trim(),
      tipo: TipoAgrupacion.manzana,
      cantidad: int.tryParse(cantidad.text) ?? 0,
    );
  }

  void dispose() {
    nombre.dispose();
    cantidad.dispose();
  }
}
