import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/utils/formato_telefono.dart';
import '../../../../core/utils/rut_validator.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/empleado.dart';

class TarjetaEmpleado extends StatefulWidget {
  const TarjetaEmpleado({
    super.key,
    required this.empleado,
    required this.ocupado,
    required this.onActualizarSueldo,
    required this.onEliminar,
  });

  final Empleado empleado;
  final bool ocupado;
  final ValueChanged<int> onActualizarSueldo;
  final VoidCallback onEliminar;

  @override
  State<TarjetaEmpleado> createState() => _TarjetaEmpleadoState();
}

class _TarjetaEmpleadoState extends State<TarjetaEmpleado> {
  late final TextEditingController _sueldoController;
  late bool _editandoSueldo;

  @override
  void initState() {
    super.initState();
    _editandoSueldo = !widget.empleado.tieneSueldo;
    _sueldoController = TextEditingController(
      text: widget.empleado.sueldoBruto?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(TarjetaEmpleado oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.empleado.sueldoBruto != widget.empleado.sueldoBruto &&
        widget.empleado.tieneSueldo) {
      _editandoSueldo = false;
      _sueldoController.text = widget.empleado.sueldoBruto!.toString();
    }
  }

  @override
  void dispose() {
    _sueldoController.dispose();
    super.dispose();
  }

  Future<void> _confirmarSueldo() async {
    final monto = int.tryParse(_sueldoController.text.trim());
    if (monto == null || monto < 1) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Actualizar sueldo'),
        content: Text(
          'Estás a punto de declarar el sueldo ${formatearPrecio(monto)} '
          'de este trabajador.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      widget.onActualizarSueldo(monto);
    }
  }

  void _editarSueldo() {
    setState(() {
      _sueldoController.text = widget.empleado.sueldoBruto?.toString() ?? '';
      _editandoSueldo = true;
    });
  }

  void _cancelarEdicion() {
    setState(() {
      _sueldoController.text = widget.empleado.sueldoBruto?.toString() ?? '';
      _editandoSueldo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final empleado = widget.empleado;
    final puedeEditar = empleado.tieneSueldo && _editandoSueldo;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: p.border),
                  ),
                  child: Icon(
                    Icons.cleaning_services_outlined,
                    color: p.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        empleado.nombreCompleto,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'RUT ${RutValidator.formatear(empleado.rut)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.lg,
                        runSpacing: AppSpacing.xs,
                        children: [
                          _dato(context, 'Ocupación', empleado.ocupacion),
                          _dato(
                            context,
                            'Teléfono',
                            formatearTelefono(empleado.telefono),
                          ),
                          _dato(
                            context,
                            'Emergencia',
                            formatearTelefono(empleado.telefonoEmergencia),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar trabajador',
                  onPressed: widget.ocupado ? null : widget.onEliminar,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(color: p.border, height: 1),
            const SizedBox(height: AppSpacing.md),
            if (!_editandoSueldo && empleado.tieneSueldo)
              Row(
                children: [
                  Icon(Icons.lock_outline_rounded, size: 18, color: p.inkMuted),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sueldo bruto',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: p.inkMuted,
                          ),
                        ),
                        Text(
                          formatearPrecio(empleado.sueldoBruto!),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: widget.ocupado ? null : _editarSueldo,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar sueldo'),
                  ),
                ],
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final campo = _campoSueldo();
                  final boton = _botonSueldo();
                  final cancelar = puedeEditar
                      ? TextButton(
                          onPressed: widget.ocupado ? null : _cancelarEdicion,
                          child: const Text('Cancelar'),
                        )
                      : null;

                  if (constraints.maxWidth < 420) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        campo,
                        const SizedBox(height: AppSpacing.sm),
                        boton,
                        ?cancelar,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: campo),
                      const SizedBox(width: AppSpacing.sm),
                      boton,
                      if (cancelar != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        cancelar,
                      ],
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _campoSueldo() {
    return TextField(
      controller: _sueldoController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(
        labelText: 'Sueldo bruto (CLP)',
        hintText: 'Ej. 550000',
        isDense: true,
      ),
    );
  }

  Widget _botonSueldo() {
    return FilledButton(
      onPressed:
          widget.ocupado || int.tryParse(_sueldoController.text.trim()) == null
          ? null
          : _confirmarSueldo,
      child: const Text('Actualizar sueldo'),
    );
  }

  Widget _dato(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: context.palette.inkMuted,
          ),
        ),
        Text(value, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
