import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../utils/fecha_reserva.dart';

class BloquearDiaDialog {
  const BloquearDiaDialog._();

  static Future<String?> mostrar(
    BuildContext context, {
    required EspacioReservable espacio,
    required DateTime fecha,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _BloquearDiaForm(espacio: espacio, fecha: fecha),
    );
  }
}

class _BloquearDiaForm extends StatefulWidget {
  const _BloquearDiaForm({required this.espacio, required this.fecha});

  final EspacioReservable espacio;
  final DateTime fecha;

  @override
  State<_BloquearDiaForm> createState() => _BloquearDiaFormState();
}

class _BloquearDiaFormState extends State<_BloquearDiaForm> {
  final _formKey = GlobalKey<FormState>();
  final _motivo = TextEditingController();

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_motivo.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bloquear día',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${widget.espacio.nombre} · '
                  '${fechaCortaReserva(widget.fecha)}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'El residente verá este día como no disponible y no verá '
                  'el motivo del bloqueo.',
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _motivo,
                  autofocus: true,
                  maxLines: 3,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Motivo del bloqueo',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (valor) {
                    final texto = valor?.trim() ?? '';
                    if (texto.isEmpty) return 'Ingresa el motivo del bloqueo.';
                    if (texto.length > 200) {
                      return 'El motivo no puede superar los 200 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: _enviar,
                      icon: const Icon(Icons.block_rounded),
                      label: const Text('Bloquear día'),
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
