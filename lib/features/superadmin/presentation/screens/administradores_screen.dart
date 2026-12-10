import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/administradores_bloc.dart';
import '../widgets/dialogo_nuevo_administrador.dart';
import '../widgets/superadmin_shell.dart';

class AdministradoresScreen extends StatefulWidget {
  const AdministradoresScreen({super.key});

  @override
  State<AdministradoresScreen> createState() => _AdministradoresScreenState();
}

class _AdministradoresScreenState extends State<AdministradoresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final bloc = context.read<AdministradoresBloc>();
      final state = bloc.state;
      if (state.administradores.isEmpty && !state.cargando) {
        bloc.add(const AdministradoresSolicitados());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final usuario = auth is AuthSuccess ? auth.usuario : null;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return SuperadminShell(
      usuario: usuario,
      selectedRoute: AppRoutes.superadminAdministradores,
      body: BlocConsumer<AdministradoresBloc, AdministradoresState>(
        listener: (context, state) {
          if (state.exito) {
            Navigator.of(context, rootNavigator: true).maybePop();
          }
          if (state.mensaje != null) {
            final theme = Theme.of(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.mensaje!),
                  backgroundColor: state.exito
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
              );
            context.read<AdministradoresBloc>().add(
              const AdministradoresMensajeConsumido(),
            );
          }
        },
        builder: (context, state) {
          if (state.cargando && state.administradores.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return AppContent(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<AdministradoresBloc>().add(
                  const AdministradoresSolicitados(),
                );
              },
              child: AppScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  SectionHeader(
                    title: 'Administradores',
                    subtitle: 'Cuentas con acceso a la administración',
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => _abrirDialogo(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Nuevo administrador'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (state.cargando) const LinearProgressIndicator(),
                  if (state.administradores.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xl,
                      ),
                      child: AppEmptyState(
                        icon: Icons.manage_accounts_outlined,
                        title: 'Aún no hay administradores',
                        message:
                            'Crea la primera cuenta para que pueda gestionar '
                            'uno o más recintos.',
                        actionLabel: 'Nuevo administrador',
                        onAction: () => _abrirDialogo(context),
                      ),
                    )
                  else
                    ...state.administradores.map(
                      (administrador) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.admin_panel_settings),
                            ),
                            title: Text(administrador.nombre),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(administrador.correo),
                                if (administrador.proyectos.isEmpty)
                                  const Text(
                                    'Sin proyecto asignado',
                                    style: TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  )
                                else
                                  Text(
                                    administrador.proyectos
                                        .map((proyecto) => proyecto.nombre)
                                        .join(', '),
                                  ),
                              ],
                            ),
                            isThreeLine: true,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _abrirDialogo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const DialogoNuevoAdministrador(),
    );
  }
}
