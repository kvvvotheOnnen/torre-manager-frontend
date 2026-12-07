import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';

class CrearVotacionData {
  const CrearVotacionData({
    required this.titulo,
    required this.descripcion,
    required this.fechaInicio,
    required this.fechaFin,
    required this.opciones,
  });

  final String titulo;
  final String descripcion;
  final DateTime fechaInicio;
  final DateTime fechaFin;
  final List<String> opciones;
}

class CrearVotacionDialog extends StatefulWidget {
  const CrearVotacionDialog({super.key});

  @override
  State<CrearVotacionDialog> createState() => _CrearVotacionDialogState();
}

class _CrearVotacionDialogState extends State<CrearVotacionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _opcion1Controller = TextEditingController(text: 'Apruebo');
  final _opcion2Controller = TextEditingController(text: 'Rechazo');

  DateTime? _inicio;
  DateTime? _fin;
  String? _error;

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _opcion1Controller.dispose();
    _opcion2Controller.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha({required bool inicio}) async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final firstDate = inicio ? hoy : (_inicio ?? hoy);
    final initialDate = inicio ? (_inicio ?? hoy) : (_fin ?? _inicio ?? hoy);

    final seleccionada = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: hoy.add(const Duration(days: 730)),
    );

    if (seleccionada == null) return;

    setState(() {
      if (inicio) {
        _inicio = seleccionada;
        if (_fin != null && _fin!.isBefore(seleccionada)) {
          _fin = seleccionada;
        }
      } else {
        _fin = seleccionada;
      }
      _error = null;
    });
  }

  void _publicar() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_inicio == null || _fin == null) {
      setState(() => _error = 'Debes indicar la fecha de inicio y de término.');
      return;
    }

    if (_fin!.isBefore(_inicio!)) {
      setState(
        () => _error = 'La fecha de término no puede ser anterior al inicio.',
      );
      return;
    }

    final opcion1 = _opcion1Controller.text.trim();
    final opcion2 = _opcion2Controller.text.trim();

    if (opcion1.isEmpty || opcion2.isEmpty) {
      setState(() => _error = 'Las dos opciones son obligatorias.');
      return;
    }

    if (opcion1.toLowerCase() == opcion2.toLowerCase()) {
      setState(() => _error = 'Las opciones deben ser distintas.');
      return;
    }

    Navigator.of(context).pop(
      CrearVotacionData(
        titulo: _tituloController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        fechaInicio: _inicio!,
        fechaFin: _fin!,
        opciones: [opcion1, opcion2],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Crear votación', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _tituloController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Título'),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'El título es obligatorio.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descripcionController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                  validator: (valor) => (valor == null || valor.trim().isEmpty)
                      ? 'La descripción es obligatoria.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _CampoFecha(
                        label: 'Inicio',
                        fecha: _inicio,
                        onTap: () => _seleccionarFecha(inicio: true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _CampoFecha(
                        label: 'Término',
                        fecha: _fin,
                        onTap: () => _seleccionarFecha(inicio: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _opcion1Controller,
                        decoration: const InputDecoration(
                          labelText: 'Opción 1',
                        ),
                        validator: (valor) =>
                            (valor == null || valor.trim().isEmpty)
                            ? 'Obligatoria.'
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextFormField(
                        controller: _opcion2Controller,
                        decoration: const InputDecoration(
                          labelText: 'Opción 2',
                        ),
                        validator: (valor) =>
                            (valor == null || valor.trim().isEmpty)
                            ? 'Obligatoria.'
                            : null,
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(color: p.danger),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: _publicar,
                      child: const Text('Publicar'),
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

class _CampoFecha extends StatelessWidget {
  const _CampoFecha({
    required this.label,
    required this.fecha,
    required this.onTap,
  });

  final String label;
  final DateTime? fecha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdAll,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            Expanded(
              child: Text(
                fecha == null ? 'Seleccionar' : formatearFecha(fecha),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: fecha == null ? p.inkMuted : null,
                ),
              ),
            ),
            Icon(Icons.calendar_month_outlined, size: 18, color: p.inkMuted),
          ],
        ),
      ),
    );
  }
}
