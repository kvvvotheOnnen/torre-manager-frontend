import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/nuevo_administrador.dart';
import '../bloc/administradores_bloc.dart';
import '../bloc/superadmin_bloc.dart';

class DialogoNuevoAdministrador extends StatefulWidget {
  const DialogoNuevoAdministrador({
    super.key,
    this.modoPendiente = false,
    this.mostrarSelectorProyectos = true,
  });

  /// Cuando es true, el diálogo no crea la cuenta: devuelve un
  /// [NuevoAdministrador] mediante `Navigator.pop` para crearla después.
  final bool modoPendiente;

  final bool mostrarSelectorProyectos;

  @override
  State<DialogoNuevoAdministrador> createState() =>
      _DialogoNuevoAdministradorState();
}

class _DialogoNuevoAdministradorState extends State<DialogoNuevoAdministrador> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final Set<String> _proyectosSeleccionados = {};
  bool _obscure = true;

  @override
  void initState() {
    super.initState();

    if (!widget.modoPendiente && widget.mostrarSelectorProyectos) {
      final superadmin = context.read<SuperadminBloc>();
      if (superadmin.state.proyectos.isEmpty && !superadmin.state.cargando) {
        superadmin.add(const ProyectosSolicitados());
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();
    final password = _passwordController.text;

    if (widget.modoPendiente) {
      Navigator.of(context).pop(
        NuevoAdministrador(nombre: nombre, correo: correo, password: password),
      );
      return;
    }

    context.read<AdministradoresBloc>().add(
      AdministradorCreado(
        nombre: nombre,
        correo: correo,
        password: password,
        proyectoIds: _proyectosSeleccionados.toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdministradoresBloc, AdministradoresState>(
      builder: (context, state) {
        return AlertDialog(
          title: const Text('Nuevo administrador'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nombreController,
                    enabled: !state.guardando,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                    ),
                    validator: (value) => (value?.trim().isEmpty ?? true)
                        ? 'Ingresa un nombre'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _correoController,
                    enabled: !state.guardando,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return 'Ingresa un correo';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Correo inválido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    enabled: !state.guardando,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: 'Contraseña (mín. 8 caracteres)',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (value) =>
                        (value ?? '').length < 8 ? 'Mínimo 8 caracteres' : null,
                  ),
                  if (widget.modoPendiente) ...[
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'La cuenta se creará y anexará al proyecto cuando '
                        'finalices la creación.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ] else if (widget.mostrarSelectorProyectos) ...[
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Proyectos (opcional)',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Anexa la cuenta a uno o más proyectos. Puedes hacerlo '
                        'también luego desde la edición del proyecto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(height: 4),
                    BlocBuilder<SuperadminBloc, SuperadminState>(
                      builder: (context, superadminState) {
                        if (superadminState.proyectos.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              superadminState.cargando
                                  ? 'Cargando proyectos...'
                                  : 'No hay proyectos disponibles.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        }

                        return ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 180),
                          child: SingleChildScrollView(
                            child: Column(
                              children: superadminState.proyectos
                                  .map(
                                    (proyecto) => CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      dense: true,
                                      value: _proyectosSeleccionados.contains(
                                        proyecto.id,
                                      ),
                                      title: Text(proyecto.nombre),
                                      onChanged: state.guardando
                                          ? null
                                          : (value) => setState(() {
                                              if (value ?? false) {
                                                _proyectosSeleccionados.add(
                                                  proyecto.id,
                                                );
                                              } else {
                                                _proyectosSeleccionados.remove(
                                                  proyecto.id,
                                                );
                                              }
                                            }),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: state.guardando
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: state.guardando ? null : _submit,
              child: state.guardando
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.modoPendiente ? 'Agregar' : 'Registrar'),
            ),
          ],
        );
      },
    );
  }
}
