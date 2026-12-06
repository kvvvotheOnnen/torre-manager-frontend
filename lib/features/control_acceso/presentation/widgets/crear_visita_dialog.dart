import 'package:flutter/material.dart';

import '../../domain/entities/unidad_disponible.dart';

class DatosVisita {
  const DatosVisita({
    required this.unidadPrincipalId,
    required this.nombreVisitante,
    required this.documento,
    required this.telefono,
    required this.cantidadPersonas,
    required this.fecha,
    required this.horaDesde,
    required this.horaHasta,
    required this.requiereEstacionamiento,
    required this.patente,
    required this.notas,
  });

  final String unidadPrincipalId;
  final String nombreVisitante;
  final String? documento;
  final String? telefono;
  final int cantidadPersonas;
  final DateTime fecha;
  final String horaDesde;
  final String horaHasta;
  final bool requiereEstacionamiento;
  final String? patente;
  final String? notas;
}

class CrearVisitaDialog extends StatefulWidget {
  const CrearVisitaDialog({super.key, required this.unidades});

  final List<UnidadDisponible> unidades;

  static Future<DatosVisita?> mostrar(
    BuildContext context, {
    required List<UnidadDisponible> unidades,
  }) {
    return showDialog<DatosVisita>(
      context: context,
      builder: (context) => CrearVisitaDialog(unidades: unidades),
    );
  }

  @override
  State<CrearVisitaDialog> createState() => _CrearVisitaDialogState();
}

class _CrearVisitaDialogState extends State<CrearVisitaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _documento = TextEditingController();
  final _telefono = TextEditingController();
  final _personas = TextEditingController(text: '1');
  final _patente = TextEditingController();
  final _notas = TextEditingController();
  String? _unidadId;
  DateTime _fecha = DateTime.now();
  TimeOfDay _desde = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _hasta = const TimeOfDay(hour: 21, minute: 0);
  bool _requiereEstacionamiento = false;

  @override
  void initState() {
    super.initState();
    if (widget.unidades.isNotEmpty) {
      _unidadId = widget.unidades.first.id;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _documento.dispose();
    _telefono.dispose();
    _personas.dispose();
    _patente.dispose();
    _notas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva visita'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.unidades.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'No tienes unidades disponibles para autorizar visitas.',
                    ),
                  ),
                DropdownButtonFormField<String>(
                  initialValue: _unidadId,
                  decoration: const InputDecoration(labelText: 'Unidad'),
                  items: widget.unidades
                      .map(
                        (unidad) => DropdownMenuItem(
                          value: unidad.id,
                          child: Text(unidad.etiqueta),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (valor) => setState(() => _unidadId = valor),
                  validator: (valor) =>
                      valor == null ? 'Selecciona una unidad.' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nombre,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del visitante',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (valor) => (valor ?? '').trim().isEmpty
                      ? 'Ingresa el nombre.'
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _documento,
                        decoration: const InputDecoration(
                          labelText: 'Documento (opcional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _telefono,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono (opcional)',
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _personas,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad de personas',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (valor) {
                    final cantidad = int.tryParse(valor ?? '');
                    if (cantidad == null || cantidad < 1 || cantidad > 50) {
                      return 'Entre 1 y 50.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _seleccionarFecha,
                        icon: const Icon(Icons.event_outlined),
                        label: Text(_fechaTexto(_fecha)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _seleccionarHora(desde: true),
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text('Desde ${_horaTexto(_desde)}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _seleccionarHora(desde: false),
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text('Hasta ${_horaTexto(_hasta)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Requiere estacionamiento de visita'),
                  subtitle: const Text(
                    'Se asigna un espacio disponible al registrar la entrada.',
                  ),
                  value: _requiereEstacionamiento,
                  onChanged: (valor) =>
                      setState(() => _requiereEstacionamiento = valor),
                ),
                if (_requiereEstacionamiento) ...[
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _patente,
                    decoration: const InputDecoration(
                      labelText: 'Patente del vehículo',
                    ),
                    textCapitalization: TextCapitalization.characters,
                    validator: (valor) => (valor ?? '').trim().isEmpty
                        ? 'Ingresa la patente.'
                        : null,
                  ),
                ],
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notas,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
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
          onPressed: widget.unidades.isEmpty ? null : _guardar,
          child: const Text('Autorizar visita'),
        ),
      ],
    );
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (fecha != null) setState(() => _fecha = fecha);
  }

  Future<void> _seleccionarHora({required bool desde}) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: desde ? _desde : _hasta,
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (hora == null) return;
    setState(() {
      if (desde) {
        _desde = hora;
      } else {
        _hasta = hora;
      }
    });
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    if (_horaTexto(_hasta).compareTo(_horaTexto(_desde)) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La hora de término debe ser posterior al inicio.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      DatosVisita(
        unidadPrincipalId: _unidadId!,
        nombreVisitante: _nombre.text.trim(),
        documento: _limpiar(_documento.text),
        telefono: _limpiar(_telefono.text),
        cantidadPersonas: int.parse(_personas.text),
        fecha: _fecha,
        horaDesde: _horaTexto(_desde),
        horaHasta: _horaTexto(_hasta),
        requiereEstacionamiento: _requiereEstacionamiento,
        patente: _require(_requiereEstacionamiento, _patente.text),
        notas: _limpiar(_notas.text),
      ),
    );
  }

  String _fechaTexto(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year}';
  }

  String _horaTexto(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String? _limpiar(String valor) {
    final texto = valor.trim();
    return texto.isEmpty ? null : texto;
  }

  String? _require(bool activo, String valor) {
    if (!activo) return null;
    return valor.trim().toUpperCase();
  }
}
