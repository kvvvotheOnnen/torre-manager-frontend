import 'package:flutter/material.dart';

import '../../domain/entities/administrador.dart';

class DialogoAnexarAdministradores extends StatefulWidget {
  const DialogoAnexarAdministradores({
    super.key,
    required this.candidatos,
    required this.cuposDisponibles,
  });

  final List<Administrador> candidatos;
  final int cuposDisponibles;

  @override
  State<DialogoAnexarAdministradores> createState() =>
      _DialogoAnexarAdministradoresState();
}

class _DialogoAnexarAdministradoresState
    extends State<DialogoAnexarAdministradores> {
  final Set<String> _seleccionados = {};

  void _alternar(Administrador administrador) {
    setState(() {
      if (_seleccionados.contains(administrador.id)) {
        _seleccionados.remove(administrador.id);
        return;
      }

      if (_seleccionados.length >= widget.cuposDisponibles) return;

      _seleccionados.add(administrador.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Anexar administradores'),
      content: SizedBox(
        width: 520,
        child: widget.candidatos.isEmpty
            ? const Text(
                'No hay administradores de otros proyectos disponibles para anexar.',
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Puedes anexar hasta ${widget.cuposDisponibles} '
                        'administrador(es) más.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final administrador in widget.candidatos)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: _seleccionados.contains(administrador.id),
                        title: Text(administrador.nombre),
                        subtitle: Text(
                          administrador.proyectos.isEmpty
                              ? administrador.correo
                              : '${administrador.correo} · '
                                    '${administrador.proyectos.map((p) => p.nombre).join(', ')}',
                        ),
                        onChanged:
                            _seleccionados.length >= widget.cuposDisponibles &&
                                !_seleccionados.contains(administrador.id)
                            ? null
                            : (_) => _alternar(administrador),
                      ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _seleccionados.isEmpty
              ? null
              : () => Navigator.of(context).pop(_seleccionados.toList()),
          child: const Text('Anexar seleccionados'),
        ),
      ],
    );
  }
}
