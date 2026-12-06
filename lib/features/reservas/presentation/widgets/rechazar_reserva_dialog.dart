import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/reserva.dart';
import '../utils/fecha_reserva.dart';

class RechazarReservaDialog {
  const RechazarReservaDialog._();

  static Future<String?> mostrar(
    BuildContext context, {
    required Reserva reserva,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RechazarReservaForm(reserva: reserva),
    );
  }
}

class _RechazarReservaForm extends StatefulWidget {
  const _RechazarReservaForm({required this.reserva});

  final Reserva reserva;

  @override
  State<_RechazarReservaForm> createState() => _RechazarReservaFormState();
}

class _RechazarReservaFormState extends State<_RechazarReservaForm> {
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
                  'Rechazar reserva',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${widget.reserva.espacioNombre} · '
                  '${fechaCortaReserva(widget.reserva.fecha)}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'El residente verá este motivo en el detalle de su reserva.',
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _motivo,
                  autofocus: true,
                  maxLines: 3,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Motivo del rechazo',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (valor) {
                    final texto = valor?.trim() ?? '';
                    if (texto.isEmpty) return 'Ingresa el motivo del rechazo.';
                    if (texto.length > 100) {
                      return 'El motivo no puede superar los 100 caracteres.';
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
                      icon: const Icon(Icons.close_rounded),
                      label: const Text('Rechazar'),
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
