import 'package:flutter/material.dart';

import '../../domain/entities/configuracion_control_acceso.dart';

class ConfiguracionControlAccesoForm extends StatefulWidget {
  const ConfiguracionControlAccesoForm({
    super.key,
    required this.configuracion,
    required this.procesando,
    required this.onGuardar,
  });

  final ConfiguracionControlAcceso? configuracion;
  final bool procesando;
  final void Function(String horaLimite, int minutosTolerancia) onGuardar;

  @override
  State<ConfiguracionControlAccesoForm> createState() =>
      _ConfiguracionControlAccesoFormState();
}

class _ConfiguracionControlAccesoFormState
    extends State<ConfiguracionControlAccesoForm> {
  final _formKey = GlobalKey<FormState>();
  final _tolerancia = TextEditingController();
  late TimeOfDay _hora;

  @override
  void initState() {
    super.initState();
    _hora = _parseHora(widget.configuracion?.horaLimiteEstacionamientoVisita);
    _tolerancia.text = (widget.configuracion?.minutosTolerancia ?? 15)
        .toString();
  }

  @override
  void didUpdateWidget(covariant ConfiguracionControlAccesoForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.configuracion != widget.configuracion) {
      _hora = _parseHora(widget.configuracion?.horaLimiteEstacionamientoVisita);
      _tolerancia.text = (widget.configuracion?.minutosTolerancia ?? 15)
          .toString();
    }
  }

  @override
  void dispose() {
    _tolerancia.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estacionamiento de visitas',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Define hasta qué hora del mismo día puede ocupar un visitante '
            'un estacionamiento de visita.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _seleccionarHora,
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text('Hora límite ${_horaTexto(_hora)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _tolerancia,
                  decoration: const InputDecoration(
                    labelText: 'Tolerancia (minutos)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (valor) {
                    final minutos = int.tryParse(valor ?? '');
                    if (minutos == null || minutos < 0 || minutos > 120) {
                      return 'Entre 0 y 120.';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: widget.procesando ? null : _guardar,
            icon: widget.procesando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Guardar configuración'),
          ),
        ],
      ),
    );
  }

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(context: context, initialTime: _hora);
    if (hora != null) setState(() => _hora = hora);
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    widget.onGuardar(_horaTexto(_hora), int.parse(_tolerancia.text));
  }

  TimeOfDay _parseHora(String? hora) {
    final partes = (hora ?? '22:00').split(':');
    return TimeOfDay(
      hour: int.tryParse(partes.first) ?? 22,
      minute: partes.length > 1 ? int.tryParse(partes[1]) ?? 0 : 0,
    );
  }

  String _horaTexto(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
