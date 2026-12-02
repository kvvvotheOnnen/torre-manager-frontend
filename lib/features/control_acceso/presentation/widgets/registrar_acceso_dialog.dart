import 'package:flutter/material.dart';

import '../../../../core/widgets/buscador_unidad.dart';
import '../../domain/entities/estacionamiento.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../../domain/entities/visita.dart';

class DatosAcceso {
  const DatosAcceso({
    required this.tipoPersona,
    required this.nombre,
    this.visitaId,
    this.unidadPrincipalId,
    this.usuarioResidenteId,
    this.documento,
    this.patente,
    required this.usarEstacionamiento,
    this.estacionamientoId,
    this.observaciones,
  });

  final String tipoPersona;
  final String? visitaId;
  final String? unidadPrincipalId;
  final String? usuarioResidenteId;
  final String nombre;
  final String? documento;
  final String? patente;
  final bool usarEstacionamiento;
  final String? estacionamientoId;
  final String? observaciones;
}

enum _ModoAcceso { residencia, visitaEsperada, visitaEspontanea }

class RegistrarAccesoDialog extends StatefulWidget {
  const RegistrarAccesoDialog({
    super.key,
    required this.unidades,
    required this.visitasEsperadas,
    required this.estacionamientos,
  });

  final List<UnidadConOcupantes> unidades;
  final List<Visita> visitasEsperadas;
  final List<Estacionamiento> estacionamientos;

  static Future<DatosAcceso?> mostrar(
    BuildContext context, {
    required List<UnidadConOcupantes> unidades,
    required List<Visita> visitasEsperadas,
    required List<Estacionamiento> estacionamientos,
  }) {
    return showDialog<DatosAcceso>(
      context: context,
      builder: (context) => RegistrarAccesoDialog(
        unidades: unidades,
        visitasEsperadas: visitasEsperadas,
        estacionamientos: estacionamientos,
      ),
    );
  }

  @override
  State<RegistrarAccesoDialog> createState() => _RegistrarAccesoDialogState();
}

class _RegistrarAccesoDialogState extends State<RegistrarAccesoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _documento = TextEditingController();
  final _patente = TextEditingController();
  final _observaciones = TextEditingController();
  _ModoAcceso _modo = _ModoAcceso.residencia;
  String? _unidadId;
  String? _ocupanteId;
  String? _visitaId;
  String? _estacionamientoId;
  bool _usarEstacionamiento = false;

  UnidadConOcupantes? get _unidadSeleccionada {
    for (final unidad in widget.unidades) {
      if (unidad.id == _unidadId) return unidad;
    }
    return null;
  }

  Visita? get _visitaSeleccionada {
    for (final visita in widget.visitasEsperadas) {
      if (visita.id == _visitaId) return visita;
    }
    return null;
  }

  List<Estacionamiento> get _estacionamientosDisponibles {
    if (_modo == _ModoAcceso.visitaEsperada ||
        _modo == _ModoAcceso.visitaEspontanea) {
      return widget.estacionamientos
          .where((e) => e.esVisita && e.disponible)
          .toList(growable: false);
    }

    return (_unidadSeleccionada?.estacionamientos ?? const [])
        .where((e) => e.disponible)
        .toList(growable: false);
  }

  bool get _esVisita =>
      _modo == _ModoAcceso.visitaEsperada ||
      _modo == _ModoAcceso.visitaEspontanea;

  @override
  void initState() {
    super.initState();
    _sincronizarOcupante();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _documento.dispose();
    _patente.dispose();
    _observaciones.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unidades = _unidadSeleccionada?.residentes ?? const [];
    final visita = _visitaSeleccionada;
    final spots = _estacionamientosDisponibles;

    return AlertDialog(
      title: const Text('Registrar entrada'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<_ModoAcceso>(
                  segments: const [
                    ButtonSegment(
                      value: _ModoAcceso.residencia,
                      label: Text('Residente'),
                      icon: Icon(Icons.home_outlined),
                    ),
                    ButtonSegment(
                      value: _ModoAcceso.visitaEsperada,
                      label: Text('Visita'),
                      icon: Icon(Icons.person_pin_circle_outlined),
                    ),
                    ButtonSegment(
                      value: _ModoAcceso.visitaEspontanea,
                      label: Text('Espontánea'),
                      icon: Icon(Icons.add_circle_outline),
                    ),
                  ],
                  selected: {_modo},
                  onSelectionChanged: (seleccion) {
                    setState(() {
                      _modo = seleccion.first;
                      _visitaId = null;
                      _ocupanteId = null;
                      _usarEstacionamiento = false;
                      _estacionamientoId = null;
                      _nombre.clear();
                      _documento.clear();
                      if (_modo == _ModoAcceso.residencia) {
                        _sincronizarOcupante();
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                if (_modo == _ModoAcceso.visitaEsperada) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _visitaId,
                    decoration: const InputDecoration(
                      labelText: 'Visita esperada de hoy',
                    ),
                    items: widget.visitasEsperadas
                        .where((v) => v.estado.estaActiva)
                        .map(
                          (visita) => DropdownMenuItem(
                            value: visita.id,
                            child: Text(
                              '${visita.nombreVisitante} · ${visita.unidadIdentificador} · ${visita.rangoHorario}',
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (valor) {
                      setState(() {
                        _visitaId = valor;
                        final seleccionada = _visitaSeleccionada;
                        if (seleccionada != null) {
                          _unidadId = seleccionada.unidadPrincipalId;
                          _nombre.text = seleccionada.nombreVisitante;
                          _documento.text = seleccionada.documento ?? '';
                          _usarEstacionamiento =
                              seleccionada.requiereEstacionamiento;
                          _estacionamientoId = null;
                        }
                      });
                    },
                    validator: (valor) =>
                        valor == null ? 'Selecciona una visita.' : null,
                  ),
                  if (visita != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${visita.unidadIdentificador} · ${visita.cantidadPersonas} personas · ${visita.rangoHorario}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ] else ...[
                  BuscadorUnidad<UnidadConOcupantes>(
                    items: widget.unidades,
                    seleccionado: _unidadSeleccionada,
                    onSeleccionado: (unidad) {
                      setState(() {
                        _unidadId = unidad?.id;
                        _ocupanteId = null;
                        _estacionamientoId = null;
                        _nombre.clear();
                        _sincronizarOcupante();
                      });
                    },
                    etiqueta: (unidad) => unidad.etiqueta,
                    textoBusqueda: (unidad) => [
                      unidad.etiqueta,
                      ...unidad.residentes.map((residente) => residente.nombre),
                    ].join(' '),
                    subtitulo: (unidad) {
                      final nombres = unidad.residentes
                          .map((residente) => residente.nombre)
                          .where((nombre) => nombre.trim().isNotEmpty)
                          .toList(growable: false);
                      return nombres.isEmpty ? null : nombres.join(' · ');
                    },
                    label: 'Unidad',
                    hint: 'Busca por edificio, unidad o residente',
                    loadingMessage: 'Cargando unidades...',
                    emptyMessage: 'Sin coincidencias',
                    contadorSuffix: 'unidades cargadas',
                    validator: (unidad) =>
                        unidad == null ? 'Selecciona una unidad.' : null,
                  ),
                  if (_modo == _ModoAcceso.residencia) ...[
                    if (_unidadId == null) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Selecciona una unidad para ver sus residentes.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 10),
                      if (unidades.isEmpty)
                        TextFormField(
                          controller: _nombre,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la persona',
                          ),
                          validator: (valor) => (valor ?? '').trim().isEmpty
                              ? 'Ingresa el nombre.'
                              : null,
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: _ocupanteId,
                          decoration: const InputDecoration(
                            labelText: 'Residente o propietario',
                          ),
                          items: unidades
                              .map(
                                (ocupante) => DropdownMenuItem(
                                  value: ocupante.usuarioId,
                                  child: Text(
                                    '${ocupante.nombre} · ${ocupante.tipoVinculo}',
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (valor) {
                            setState(() {
                              _ocupanteId = valor;
                              final ocupante = _primero(
                                unidades,
                                (u) => u.usuarioId == valor,
                              );
                              if (ocupante != null) {
                                _nombre.text = ocupante.nombre;
                              }
                            });
                          },
                          validator: (valor) =>
                              valor == null ? 'Selecciona a la persona.' : null,
                        ),
                    ],
                  ] else ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nombre,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del visitante',
                      ),
                      validator: (valor) => (valor ?? '').trim().isEmpty
                          ? 'Ingresa el nombre.'
                          : null,
                    ),
                  ],
                ],
                if (_esVisita) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _documento,
                    decoration: const InputDecoration(
                      labelText: 'Documento (opcional)',
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Registrar vehículo'),
                  subtitle: Text(
                    spots.isEmpty
                        ? 'No hay estacionamientos disponibles.'
                        : 'Patente y asignación de estacionamiento.',
                  ),
                  value: _usarEstacionamiento,
                  onChanged: (valor) {
                    if (valor && spots.isEmpty && _esVisita) return;
                    setState(() {
                      _usarEstacionamiento = valor;
                      if (!valor) _estacionamientoId = null;
                    });
                  },
                ),
                if (_usarEstacionamiento) ...[
                  TextFormField(
                    controller: _patente,
                    decoration: const InputDecoration(labelText: 'Patente'),
                    textCapitalization: TextCapitalization.characters,
                    validator: (valor) => (valor ?? '').trim().isEmpty
                        ? 'Ingresa la patente.'
                        : null,
                  ),
                  if (spots.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _estacionamientoId,
                      decoration: const InputDecoration(
                        labelText: 'Estacionamiento (opcional)',
                      ),
                      items: spots
                          .map(
                            (spot) => DropdownMenuItem(
                              value: spot.id,
                              child: Text(spot.identificador),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (valor) =>
                          setState(() => _estacionamientoId = valor),
                    ),
                  ],
                ],
                const SizedBox(height: 10),
                TextFormField(
                  controller: _observaciones,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones (opcional)',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardar,
          child: const Text('Registrar entrada'),
        ),
      ],
    );
  }

  void _sincronizarOcupante() {
    final residentes = _unidadSeleccionada?.residentes ?? const [];
    if (residentes.isEmpty) {
      _ocupanteId = null;
      _nombre.clear();
      return;
    }

    _ocupanteId ??= residentes.first.usuarioId;
    final seleccionado = _primero(
      residentes,
      (r) => r.usuarioId == _ocupanteId,
    );
    _nombre.text = seleccionado?.nombre ?? '';
  }

  T? _primero<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final visita = _visitaSeleccionada;
    final unidad = _unidadSeleccionada;
    final ocupante = unidad == null
        ? null
        : _primero(unidad.residentes, (r) => r.usuarioId == _ocupanteId);

    String tipoPersona = 'visita';
    if (_modo == _ModoAcceso.residencia) {
      tipoPersona = _tipoPersona(ocupante?.tipoVinculo);
    }

    Navigator.of(context).pop(
      DatosAcceso(
        tipoPersona: tipoPersona,
        visitaId: visita?.id,
        unidadPrincipalId: visita?.unidadPrincipalId ?? unidad?.id,
        usuarioResidenteId: _modo == _ModoAcceso.residencia
            ? ocupante?.usuarioId
            : null,
        nombre: _nombre.text.trim(),
        documento: _limpiar(_documento.text),
        patente: _usarEstacionamiento
            ? _patente.text.trim().toUpperCase()
            : null,
        usarEstacionamiento: _usarEstacionamiento,
        estacionamientoId: _usarEstacionamiento ? _estacionamientoId : null,
        observaciones: _limpiar(_observaciones.text),
      ),
    );
  }

  String _tipoPersona(String? tipoVinculo) {
    return switch (tipoVinculo) {
      'propietario' => 'propietario',
      'arrendatario' => 'arrendatario',
      'residente' => 'residente',
      'familiar' => 'familiar',
      _ => 'residente',
    };
  }

  String? _limpiar(String valor) {
    final texto = valor.trim();
    return texto.isEmpty ? null : texto;
  }
}
