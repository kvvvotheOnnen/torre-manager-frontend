import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/rut_validator.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../domain/entities/conserje.dart';
import '../bloc/conserjes_bloc.dart';

class RegistroConserjesScreen extends StatefulWidget {
  const RegistroConserjesScreen({super.key});

  @override
  State<RegistroConserjesScreen> createState() =>
      _RegistroConserjesScreenState();
}

class _RegistroConserjesScreenState extends State<RegistroConserjesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConserjesBloc>().add(const ConserjesSolicitados());

    final funciones = context.read<FuncionesDashboardBloc>();
    if (funciones.state.status == FuncionesDashboardStatus.inicial) {
      funciones.add(const FuncionesSolicitadas());
    }
  }

  Future<void> _abrirNuevoConserje() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final datos = await _NuevoConserjeDialog.mostrar(context);
    if (!mounted || datos == null) return;

    context.read<ConserjesBloc>().add(
      ConserjeCreadoSolicitado(
        nombre: datos.nombre,
        email: datos.email,
        password: datos.password,
        rut: datos.rut,
      ),
    );
  }

  Future<void> _abrirVincularConserje() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final email = await _VincularConserjeDialog.mostrar(context);
    if (!mounted || email == null) return;

    context.read<ConserjesBloc>().add(ConserjeVinculadoSolicitado(email));
  }

  Future<void> _cambiarEstado(Conserje conserje) async {
    final accion = conserje.estaActivo ? 'desactivar' : 'activar';
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${conserje.estaActivo ? 'Desactivar' : 'Activar'} conserje',
        ),
        content: Text(
          '¿Confirmas que deseas $accion a ${conserje.nombre} '
          'en este proyecto?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(conserje.estaActivo ? 'Desactivar' : 'Activar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmado != true) return;

    context.read<ConserjesBloc>().add(
      ConserjeEstadoCambiadoSolicitado(
        id: conserje.id,
        estado: conserje.estaActivo ? 'inactivo' : 'activo',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;
    final funcionesState = context.watch<FuncionesDashboardBloc>().state;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final location = GoRouterState.of(context).matchedLocation;

    return ShellFunciones(
      usuario: usuario,
      funciones: funcionesState.funciones,
      location: location,
      titulo: 'Registro de conserjes',
      body: BlocListener<ConserjesBloc, ConserjesState>(
        listenWhen: (anterior, actual) =>
            actual.mensaje != null && actual.mensaje != anterior.mensaje,
        listener: (context, state) {
          final mensaje = state.mensaje;
          if (mensaje == null) return;

          final palette = context.palette;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(mensaje),
                backgroundColor: state.mensajeEsError
                    ? palette.danger
                    : palette.success,
              ),
            );
          context.read<ConserjesBloc>().add(const MensajeConserjesConsumido());
        },
        child: BlocBuilder<ConserjesBloc, ConserjesState>(
          builder: (context, state) => _contenido(context, state),
        ),
      ),
    );
  }

  Widget _contenido(BuildContext context, ConserjesState state) {
    return AppContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final botones = Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: state.guardando ? null : _abrirNuevoConserje,
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Nuevo conserje'),
                    ),
                    OutlinedButton.icon(
                      onPressed: state.guardando
                          ? null
                          : _abrirVincularConserje,
                      icon: const Icon(Icons.link_rounded),
                      label: const Text('Vincular existente'),
                    ),
                  ],
                );

                if (constraints.maxWidth < 720) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        title: 'Conserjes del recinto',
                        subtitle: 'Gestiona el personal de conserjería del proyecto activo.',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      botones,
                    ],
                  );
                }

                return Row(
                  children: [
                    const Expanded(
                      child: SectionHeader(
                        title: 'Conserjes del recinto',
                        subtitle: 'Gestiona el personal de conserjería del proyecto activo.',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    botones,
                  ],
                );
              },
            ),
          ),
          Expanded(child: _lista(context, state)),
        ],
      ),
    );
  }

  Widget _lista(BuildContext context, ConserjesState state) {
    if (state.cargando && state.conserjes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.tieneError && state.conserjes.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'No se pudo cargar el registro',
        message: state.mensaje ?? 'Intenta nuevamente.',
        actionLabel: 'Reintentar',
        onAction: () =>
            context.read<ConserjesBloc>().add(const ConserjesSolicitados()),
      );
    }

    if (state.conserjes.isEmpty) {
      return AppEmptyState(
        icon: Icons.badge_outlined,
        title: 'Sin conserjes registrados',
        message: 'Registra el primer conserje del proyecto o vincula una cuenta existente.',
        actionLabel: 'Nuevo conserje',
        onAction: _abrirNuevoConserje,
      );
    }

    return AppScrollView(
      children: [
        for (final conserje in state.conserjes) ...[
          _TarjetaConserje(
            conserje: conserje,
            procesando: state.procesandoId == conserje.id,
            onCambiarEstado: () => _cambiarEstado(conserje),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _TarjetaConserje extends StatelessWidget {
  const _TarjetaConserje({
    required this.conserje,
    required this.procesando,
    required this.onCambiarEstado,
  });

  final Conserje conserje;
  final bool procesando;
  final VoidCallback onCambiarEstado;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final inicial = conserje.nombre.trim().isEmpty
        ? '?'
        : conserje.nombre.trim().substring(0, 1).toUpperCase();

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: p.primary.withValues(alpha: 0.12),
            child: Text(
              inicial,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conserje.nombre,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  conserje.correo,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.inkMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  conserje.rut ?? 'RUT no registrado',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: p.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          StatusPill(
            label: conserje.estaActivo ? 'Activo' : 'Inactivo',
            color: conserje.estaActivo ? p.success : p.inkMuted,
            compact: true,
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: procesando ? null : onCambiarEstado,
            child: procesando
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(conserje.estaActivo ? 'Desactivar' : 'Activar'),
          ),
        ],
      ),
    );
  }
}

class _NuevoConserjeDialog extends StatefulWidget {
  const _NuevoConserjeDialog();

  static Future<({String nombre, String email, String password, String rut})?>
  mostrar(BuildContext context) {
    return showDialog<
      ({String nombre, String email, String password, String rut})
    >(context: context, builder: (context) => const _NuevoConserjeDialog());
  }

  @override
  State<_NuevoConserjeDialog> createState() => _NuevoConserjeDialogState();
}

class _NuevoConserjeDialogState extends State<_NuevoConserjeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _rut = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _password.dispose();
    _rut.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop((
      nombre: _nombre.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      rut: _rut.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo conserje'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombre,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Ingresa un nombre'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) return 'Ingresa un correo';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return 'Correo inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _rut,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'RUT',
                  hintText: '12345678-5',
                ),
                validator: RutValidator.validar,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Contraseña temporal (mín. 8 caracteres)',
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
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Registrar')),
      ],
    );
  }
}

class _VincularConserjeDialog extends StatefulWidget {
  const _VincularConserjeDialog();

  static Future<String?> mostrar(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (context) => const _VincularConserjeDialog(),
    );
  }

  @override
  State<_VincularConserjeDialog> createState() =>
      _VincularConserjeDialogState();
}

class _VincularConserjeDialogState extends State<_VincularConserjeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Vincular conserje existente'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'La cuenta debe existir como conserje en la plataforma. '
              'Se agregará solo a este proyecto.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Correo del conserje',
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Ingresa un correo';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Correo inválido';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Vincular')),
      ],
    );
  }
}
