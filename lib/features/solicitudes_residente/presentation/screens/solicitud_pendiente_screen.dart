import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../tenant/presentation/bloc/tenant_bloc.dart';
import '../../domain/entities/solicitud_residente.dart';
import '../bloc/mi_solicitud_residente_bloc.dart';

class SolicitudPendienteScreen extends StatefulWidget {
  const SolicitudPendienteScreen({super.key});

  @override
  State<SolicitudPendienteScreen> createState() =>
      _SolicitudPendienteScreenState();
}

class _SolicitudPendienteScreenState extends State<SolicitudPendienteScreen> {
  bool _dialogoSalidaAbierto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MiSolicitudResidenteBloc>().add(const MiSolicitudCargada());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmarSalida();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: 'Volver al inicio de sesión',
            icon: const Icon(Icons.arrow_back),
            onPressed: _confirmarSalida,
          ),
          title: const Text('Mi solicitud'),
        ),
        body: BlocBuilder<MiSolicitudResidenteBloc, MiSolicitudState>(
          builder: (context, state) {
            if (state.status == MiSolicitudStatus.inicial ||
                state.status == MiSolicitudStatus.cargando) {
              return _EstadoCentrado(
                cargando: true,
                titulo: 'Consultando tu solicitud',
                mensaje: 'Estamos verificando el estado de tu postulación.',
                accionSecundaria: _volverAlLoginButton(),
              );
            }

            if (state.status == MiSolicitudStatus.error) {
              return _EstadoCentrado(
                icono: Icons.error_outline,
                titulo: 'No fue posible consultar tu solicitud',
                mensaje: state.mensaje ?? 'Intenta nuevamente en unos minutos.',
                accion: FilledButton.icon(
                  onPressed: _refrescar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
                accionSecundaria: _volverAlLoginButton(),
              );
            }

            final solicitud = state.ultima;

            if (solicitud == null) {
              return _EstadoCentrado(
                icono: Icons.description_outlined,
                titulo: 'No tienes una solicitud registrada',
                mensaje: 'Cuando envíes tu solicitud de ingreso, aparecerá aquí su estado.',
                accion: OutlinedButton(
                  onPressed: _confirmarSalida,
                  child: const Text('Volver al inicio de sesión'),
                ),
              );
            }

            return switch (solicitud.estado) {
              EstadoSolicitud.pendiente => _EstadoCentrado(
                icono: Icons.hourglass_top,
                titulo: 'Estamos revisando su solicitud',
                mensaje:
                    'Tu solicitud para la unidad ${solicitud.unidad} está siendo revisada por la administración.',
                color: theme.colorScheme.primary,
                accion: FilledButton.icon(
                  onPressed: _refrescar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Actualizar'),
                ),
                accionSecundaria: _volverAlLoginButton(),
              ),
              EstadoSolicitud.rechazada => _EstadoCentrado(
                icono: Icons.cancel_outlined,
                titulo: 'Tu solicitud fue rechazada',
                mensaje:
                    solicitud.motivoRechazo ??
                    'La administración rechazó la solicitud para la unidad ${solicitud.unidad}.',
                color: theme.colorScheme.error,
                accion: OutlinedButton(
                  onPressed: _confirmarSalida,
                  child: const Text('Volver al inicio de sesión'),
                ),
              ),
              EstadoSolicitud.aprobada => _EstadoCentrado(
                icono: Icons.check_circle_outline,
                titulo: 'Tu solicitud fue aprobada',
                mensaje:
                    'Ya tienes acceso a la unidad ${solicitud.unidad}. Recarga para entrar al dashboard.',
                color: Colors.green,
                accion: FilledButton.icon(
                  onPressed: _refrescar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Actualizar'),
                ),
                accionSecundaria: _volverAlLoginButton(),
              ),
            };
          },
        ),
      ),
    );
  }

  Widget _volverAlLoginButton() {
    return TextButton.icon(
      onPressed: _confirmarSalida,
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Volver al inicio de sesión'),
    );
  }

  void _refrescar() {
    context.read<MiSolicitudResidenteBloc>().add(const MiSolicitudCargada());
    context.read<TenantBloc>().add(const TenantResuelto());
  }

  Future<void> _confirmarSalida() async {
    if (_dialogoSalidaAbierto) return;
    _dialogoSalidaAbierto = true;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Volver al inicio de sesión'),
        content: const Text(
          'Para salir de esta pantalla debes cerrar la sesión actual. '
          'Deberás iniciar sesión nuevamente para revisar el estado de tu '
          'solicitud.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    _dialogoSalidaAbierto = false;

    if (confirmado == true && mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }
}

class _EstadoCentrado extends StatelessWidget {
  const _EstadoCentrado({
    this.icono,
    this.cargando = false,
    required this.titulo,
    required this.mensaje,
    this.accion,
    this.accionSecundaria,
    this.color,
  });

  final IconData? icono;
  final bool cargando;
  final String titulo;
  final String mensaje;
  final Widget? accion;
  final Widget? accionSecundaria;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (cargando)
                const CircularProgressIndicator()
              else
                Icon(
                  icono,
                  size: 64,
                  color: color ?? theme.colorScheme.primary,
                ),
              const SizedBox(height: 16),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(mensaje, textAlign: TextAlign.center),
              if (accion != null) ...[const SizedBox(height: 24), accion!],
              if (accionSecundaria != null) ...[
                const SizedBox(height: 8),
                accionSecundaria!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
