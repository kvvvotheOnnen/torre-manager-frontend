import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/espacio_reservable.dart';

class PrecioReferenciaDialog {
  const PrecioReferenciaDialog._();

  static Future<int?> mostrar(
    BuildContext context, {
    required EspacioReservable espacio,
  }) {
    return showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PrecioReferenciaForm(espacio: espacio),
    );
  }
}

class _PrecioReferenciaForm extends StatefulWidget {
  const _PrecioReferenciaForm({required this.espacio});

  final EspacioReservable espacio;

  @override
  State<_PrecioReferenciaForm> createState() => _PrecioReferenciaFormState();
}

class _PrecioReferenciaFormState extends State<_PrecioReferenciaForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _precio;

  @override
  void initState() {
    super.initState();
    _precio = TextEditingController(
      text: formatearMonto(widget.espacio.precioReferencia),
    );
  }

  @override
  void dispose() {
    _precio.dispose();
    super.dispose();
  }

  int? get _valor {
    final digitos = _precio.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return 0;
    return int.tryParse(digitos);
  }

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_valor ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return AlertDialog(
      title: Text('Precio de ${widget.espacio.nombre}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Este valor se usa por defecto al aprobar una reserva.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _precio,
              keyboardType: TextInputType.number,
              inputFormatters: const [FormateadorPrecio()],
              decoration: const InputDecoration(
                labelText: 'Precio de referencia (CLP)',
                prefixIcon: Icon(Icons.attach_money_rounded),
              ),
              validator: (valor) {
                final monto = _valor;
                if (monto == null) return 'Ingresa un monto válido.';
                if (monto < 0) return 'El monto no puede ser negativo.';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Usa \$0 para marcar el espacio como gratuito.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _enviar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
