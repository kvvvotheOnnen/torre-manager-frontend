import 'package:flutter/material.dart';

import '../../../../core/utils/formato_telefono.dart';
import '../../../../core/utils/rut_validator.dart';

class DatosEmpleado {
  const DatosEmpleado({
    required this.nombreCompleto,
    required this.ocupacion,
    required this.rut,
    required this.telefono,
    required this.telefonoEmergencia,
  });

  final String nombreCompleto;
  final String ocupacion;
  final String rut;
  final String telefono;
  final String telefonoEmergencia;
}

class EmpleadoFormDialog extends StatefulWidget {
  const EmpleadoFormDialog({super.key});

  static Future<DatosEmpleado?> mostrar(BuildContext context) {
    return showDialog<DatosEmpleado>(
      context: context,
      builder: (context) => const EmpleadoFormDialog(),
    );
  }

  @override
  State<EmpleadoFormDialog> createState() => _EmpleadoFormDialogState();
}

class _EmpleadoFormDialogState extends State<EmpleadoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _ocupacion = TextEditingController();
  final _rut = TextEditingController();
  final _telefono = TextEditingController();
  final _telefonoEmergencia = TextEditingController();

  @override
  void dispose() {
    _nombre.dispose();
    _ocupacion.dispose();
    _rut.dispose();
    _telefono.dispose();
    _telefonoEmergencia.dispose();
    super.dispose();
  }

  void _registrar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      DatosEmpleado(
        nombreCompleto: _nombre.text.trim(),
        ocupacion: _ocupacion.text.trim(),
        rut: RutValidator.formatear(_rut.text),
        telefono: _telefono.text.trim(),
        telefonoEmergencia: _telefonoEmergencia.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 540,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Registrar trabajador',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombre,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                  ),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'Ingresa el nombre completo.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ocupacion,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Ocupación *',
                    hintText: 'Ej. Personal de limpieza',
                  ),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'Ingresa la ocupación.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rut,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'RUT *',
                    hintText: '12345678-9',
                  ),
                  validator: RutValidator.validar,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefono,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.phone,
                  inputFormatters: const [FormateadorTelefono()],
                  decoration: const InputDecoration(labelText: 'Teléfono *'),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'Ingresa el teléfono.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefonoEmergencia,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.phone,
                  inputFormatters: const [FormateadorTelefono()],
                  decoration: const InputDecoration(
                    labelText: 'Teléfono de emergencia *',
                  ),
                  onFieldSubmitted: (_) => _registrar(),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'Ingresa el teléfono de emergencia.'
                      : null,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _registrar,
                      child: const Text('Registrar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
