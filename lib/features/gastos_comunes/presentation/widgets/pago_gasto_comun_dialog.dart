import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/boleta_gasto_comun.dart';

class PagoGastoComunDialog {
  const PagoGastoComunDialog._();

  static Future<bool?> mostrar(
    BuildContext context, {
    required BoletaGastoComun boleta,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PagoGastoComunForm(boleta: boleta),
    );
  }
}

class _PagoGastoComunForm extends StatefulWidget {
  const _PagoGastoComunForm({required this.boleta});

  final BoletaGastoComun boleta;

  @override
  State<_PagoGastoComunForm> createState() => _PagoGastoComunFormState();
}

class _PagoGastoComunFormState extends State<_PagoGastoComunForm> {
  bool _incluirMultas = true;

  Future<void> _seleccionarOpcion(bool incluirMultas) async {
    if (_incluirMultas == incluirMultas) return;

    setState(() => _incluirMultas = incluirMultas);

    if (incluirMultas) return;

    final entendido = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (avisoContext) => AlertDialog(
        title: const Text('Pagar solo gasto común'),
        content: const Text(
          'La deuda de multa se traspasará a la siguiente boleta generada, '
          'consulta con tu administrador sobre moras por multas impagas',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(avisoContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(avisoContext).pop(true),
            child: const Text('Entiendo'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (entendido == true) {
      Navigator.of(context).pop(false);
      return;
    }

    setState(() => _incluirMultas = true);
  }

  @override
  Widget build(BuildContext context) {
    final boleta = widget.boleta;
    final puedeSoloGasto = boleta.puedePagarSoloGasto;
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Pagar gasto común'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DesglosePago(boleta: boleta, incluirMultas: _incluirMultas),
          const SizedBox(height: AppSpacing.sm),
          CheckboxListTile(
            value: _incluirMultas,
            onChanged: (valor) {
              if (valor == true) {
                _seleccionarOpcion(true);
              }
            },
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Gasto común + multa'),
          ),
          CheckboxListTile(
            value: !_incluirMultas,
            enabled: puedeSoloGasto,
            onChanged: puedeSoloGasto
                ? (valor) {
                    if (valor == true) {
                      _seleccionarOpcion(false);
                    }
                  }
                : null,
            dense: true,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Solo gasto común'),
          ),
          if (!puedeSoloGasto) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'La multa es obligatoria desde la cuarta boleta: debes pagar '
              'el gasto común junto con la multa.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_incluirMultas),
          child: const Text('Pagar'),
        ),
      ],
    );
  }
}

class _DesglosePago extends StatelessWidget {
  const _DesglosePago({required this.boleta, required this.incluirMultas});

  final BoletaGastoComun boleta;
  final bool incluirMultas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FilaPago(etiqueta: 'Gasto común', monto: boleta.totalAPagar),
        if (incluirMultas)
          _FilaPago(etiqueta: 'Multa', monto: boleta.montoMultas),
        const Divider(),
        _FilaPago(
          etiqueta: incluirMultas ? 'Total gasto + multa' : 'Total a pagar',
          monto: incluirMultas ? boleta.totalConMultas : boleta.totalAPagar,
          destacado: true,
        ),
      ],
    );
  }
}

class _FilaPago extends StatelessWidget {
  const _FilaPago({
    required this.etiqueta,
    required this.monto,
    this.destacado = false,
  });

  final String etiqueta;
  final int monto;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: destacado
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            formatearPrecio(monto),
            style: destacado
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
