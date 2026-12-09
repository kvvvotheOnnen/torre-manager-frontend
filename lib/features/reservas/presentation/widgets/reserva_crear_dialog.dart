import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/espacio_reservable.dart';

class DatosNuevaReserva {
  const DatosNuevaReserva({
    required this.unidadPrincipalId,
    required this.cantidadPersonas,
    required this.motivo,
    required this.nombreResponsable,
    required this.aceptaTerminos,
  });

  final String unidadPrincipalId;
  final int cantidadPersonas;
  final String motivo;
  final String nombreResponsable;
  final bool aceptaTerminos;
}

class ReservaCrearDialog {
  const ReservaCrearDialog._();

  static Future<DatosNuevaReserva?> mostrar(
    BuildContext context, {
    required EspacioReservable espacio,
    required DateTime fecha,
    required List<UnidadReservable> unidades,
    required String nombreUsuario,
  }) {
    return showDialog<DatosNuevaReserva>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ReservaCrearForm(
        espacio: espacio,
        fecha: fecha,
        unidades: unidades,
        nombreUsuario: nombreUsuario,
      ),
    );
  }
}

class _ReservaCrearForm extends StatefulWidget {
  const _ReservaCrearForm({
    required this.espacio,
    required this.fecha,
    required this.unidades,
    required this.nombreUsuario,
  });

  final EspacioReservable espacio;
  final DateTime fecha;
  final List<UnidadReservable> unidades;
  final String nombreUsuario;

  @override
  State<_ReservaCrearForm> createState() => _ReservaCrearFormState();
}

class _ReservaCrearFormState extends State<_ReservaCrearForm> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController(text: '1');
  final _motivo = TextEditingController();
  late final TextEditingController _responsable;
  UnidadReservable? _unidad;
  bool _acepta = false;

  @override
  void initState() {
    super.initState();
    _responsable = TextEditingController(text: widget.nombreUsuario);
    if (widget.unidades.length == 1) {
      _unidad = widget.unidades.first;
    }
  }

  @override
  void dispose() {
    _cantidad.dispose();
    _motivo.dispose();
    _responsable.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      DatosNuevaReserva(
        unidadPrincipalId: _unidad!.id,
        cantidadPersonas: int.parse(_cantidad.text.trim()),
        motivo: _motivo.text.trim(),
        nombreResponsable: _responsable.text.trim(),
        aceptaTerminos: _acepta,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sinUnidades = widget.unidades.isEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Reservar ${widget.espacio.nombre}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (sinUnidades)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.12),
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(
                        color: p.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Text(
                      'No tienes unidades asociadas en este proyecto. '
                      'Contacta al administrador para poder reservar.',
                    ),
                  ),
                if (!sinUnidades)
                  DropdownButtonFormField<UnidadReservable>(
                    initialValue: _unidad,
                    decoration: const InputDecoration(
                      labelText: 'Unidad',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                    items: [
                      for (final unidad in widget.unidades)
                        DropdownMenuItem(
                          value: unidad,
                          child: Text(unidad.identificador),
                        ),
                    ],
                    onChanged: (unidad) => setState(() => _unidad = unidad),
                    validator: (unidad) =>
                        unidad == null ? 'Selecciona una unidad.' : null,
                  ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _cantidad,
                  keyboardType: TextInputType.number,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Cantidad de personas',
                    prefixIcon: const Icon(Icons.groups_outlined),
                    helperText:
                        'Máximo: ${widget.espacio.capacidad} personas.',
                  ),
                  validator: (valor) {
                    final cantidad = int.tryParse(valor?.trim() ?? '');
                    if (cantidad == null || cantidad < 1) {
                      return 'Ingresa una cantidad válida.';
                    }
                    if (cantidad > widget.espacio.capacidad) {
                      return 'La capacidad máxima es '
                          '${widget.espacio.capacidad}.';
                    }
                    return null;
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xs,
                    left: AppSpacing.xs,
                  ),
                  child: Text(
                    'La reserva cubre el día completo.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.inkMuted),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _responsable,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del responsable',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (valor) {
                    final texto = valor?.trim() ?? '';
                    if (texto.isEmpty) return 'Ingresa el nombre responsable.';
                    if (texto.length > 120) return 'Máximo 120 caracteres.';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _motivo,
                  maxLines: 3,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Motivo de la reserva',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (valor) => (valor?.trim().isEmpty ?? true)
                      ? 'Ingresa el motivo de la reserva.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                FormField<bool>(
                  initialValue: _acepta,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (valor) => valor == true
                      ? null
                      : 'Debes aceptar las condiciones de reserva.',
                  builder: (field) {
                    final tieneError = field.hasError;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Material(
                          color: p.surfaceAlt,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.mdAll,
                            side: BorderSide(
                              color: tieneError ? p.danger : p.border,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: CheckboxListTile(
                            value: field.value ?? false,
                            onChanged: (valor) {
                              final aceptado = valor ?? false;
                              setState(() => _acepta = aceptado);
                              field.didChange(aceptado);
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text(
                              'Acepto las condiciones de reserva.',
                            ),
                          ),
                        ),
                        if (tieneError)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 6,
                              left: AppSpacing.md,
                            ),
                            child: Text(
                              field.errorText!,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: p.danger),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: p.inkMuted,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'La solicitud quedará pendiente hasta que un '
                        'administrador o conserje la apruebe o rechace.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: sinUnidades ? null : _enviar,
                      icon: const Icon(Icons.event_available_rounded),
                      label: const Text('Enviar solicitud'),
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
