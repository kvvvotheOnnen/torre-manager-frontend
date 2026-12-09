import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../domain/entities/reserva.dart';

class AprobarReservaDialog {
  const AprobarReservaDialog._();

  static Future<int?> mostrar(
    BuildContext context, {
    required Reserva reserva,
    required int precioReferencia,
  }) {
    return showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AprobarReservaForm(
        reserva: reserva,
        precioReferencia: precioReferencia,
      ),
    );
  }
}

class _AprobarReservaForm extends StatefulWidget {
  const _AprobarReservaForm({
    required this.reserva,
    required this.precioReferencia,
  });

  final Reserva reserva;
  final int precioReferencia;

  @override
  State<_AprobarReservaForm> createState() => _AprobarReservaFormState();
}

class _AprobarReservaFormState extends State<_AprobarReservaForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _monto;
  late bool _usarReferencia;
  bool _confirmado = false;

  @override
  void initState() {
    super.initState();
    _usarReferencia = widget.precioReferencia > 0;
    _monto = TextEditingController(
      text: _usarReferencia ? formatearMonto(widget.precioReferencia) : '',
    );
  }

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  int? get _montoActual {
    final texto = _usarReferencia
        ? '${widget.precioReferencia}'
        : _monto.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (texto.isEmpty) return _usarReferencia ? 0 : null;
    return int.tryParse(texto);
  }

  bool get _superaReferencia {
    final monto = _montoActual;
    final ref = widget.precioReferencia;
    return ref > 0 && monto != null && monto > ref * 2;
  }

  bool get _bajoReferencia {
    final monto = _montoActual;
    final ref = widget.precioReferencia;
    return ref > 0 && monto != null && monto < ref * 0.5;
  }

  bool get _requiereConfirmacion => _superaReferencia || _bajoReferencia;

  void _enviar() {
    if (!_formKey.currentState!.validate()) return;

    final monto = _montoActual;
    if (monto == null) return;

    if (_requiereConfirmacion && !_confirmado) return;

    Navigator.of(context).pop(monto);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final referencia = widget.precioReferencia;
    final montoActual = _montoActual;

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
                  'Aprobar reserva',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${widget.reserva.espacioNombre} · '
                  '${widget.reserva.solicitanteNombre}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.price_check_rounded, color: p.accent),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          referencia > 0
                              ? 'Precio de referencia: ${formatearPrecio(referencia)}'
                              : 'Este espacio no tiene precio de referencia.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (referencia > 0)
                  RadioGroup<bool>(
                    groupValue: _usarReferencia,
                    onChanged: (valor) {
                      if (valor == null) return;
                      setState(() {
                        _usarReferencia = valor;
                        _confirmado = false;
                        if (valor) {
                          _monto.text = formatearMonto(referencia);
                        }
                      });
                    },
                    child: const Column(
                      children: [
                        RadioListTile<bool>(
                          value: true,
                          title: Text('Usar precio de referencia'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        RadioListTile<bool>(
                          value: false,
                          title: Text('Modificar precio de esta reserva'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                if (!_usarReferencia)
                  TextFormField(
                    controller: _monto,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [FormateadorPrecio()],
                    decoration: const InputDecoration(
                      labelText: 'Monto a cobrar (CLP)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    onChanged: (_) => setState(() => _confirmado = false),
                    validator: (valor) {
                      final monto = _montoActual;
                      if (monto == null) return 'Ingresa un monto válido.';
                      if (monto < 0) return 'El monto no puede ser negativo.';
                      return null;
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
                if (_requiereConfirmacion) ...[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: p.danger.withValues(alpha: 0.1),
                      borderRadius: AppRadii.mdAll,
                      border: Border.all(
                        color: p.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: p.danger,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _superaReferencia
                                    ? 'El monto supera en más del 100% el '
                                          'precio de referencia '
                                          '(${formatearPrecio(referencia)}).'
                                    : 'El monto es más de un 50% inferior al '
                                          'precio de referencia '
                                          '(${formatearPrecio(referencia)}).',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: p.danger),
                              ),
                            ),
                          ],
                        ),
                        Material(
                          color: Colors.transparent,
                          child: CheckboxListTile(
                            value: _confirmado,
                            onChanged: (valor) =>
                                setState(() => _confirmado = valor ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Entiendo el monto y deseo continuar.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (montoActual != null && montoActual > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Text(
                      'El residente deberá pagar ${formatearPrecio(montoActual)} '
                      'dentro de las próximas 7 horas.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: (_requiereConfirmacion && !_confirmado)
                          ? null
                          : _enviar,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Aprobar'),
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
