import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../../../solicitudes_residente/domain/entities/solicitud_residente.dart';
import '../../../solicitudes_residente/presentation/bloc/mi_solicitud_residente_bloc.dart';
import '../bloc/solicitar_unidad_bloc.dart';

/// Un propietario solicita otra unidad, en su proyecto o en otro.
///
/// Solo se listan unidades disponibles para el tipo elegido; una unidad
/// ocupada debe liberarla primero la administración.
class SolicitarUnidadScreen extends StatefulWidget {
  const SolicitarUnidadScreen({super.key});

  @override
  State<SolicitarUnidadScreen> createState() => _SolicitarUnidadScreenState();
}

class _SolicitarUnidadScreenState extends State<SolicitarUnidadScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SolicitarUnidadBloc>().add(const SolicitarUnidadIniciada());
    context.read<MiSolicitudResidenteBloc>().add(const MiSolicitudCargada());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitar otra unidad')),
      body: BlocConsumer<SolicitarUnidadBloc, SolicitarUnidadState>(
        listenWhen: (previo, actual) =>
            !previo.enviado && actual.enviado ||
            actual.error != null && actual.error != previo.error,
        listener: (context, state) {
          if (state.enviado) {
            context.read<MiSolicitudResidenteBloc>().add(
              const MiSolicitudCargada(),
            );
            return;
          }
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error!)));
        },
        builder: (context, state) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.maxForm),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (state.enviado)
                    _Enviada(mensaje: state.mensajeExito)
                  else
                    _Formulario(state: state),
                  const SizedBox(height: AppSpacing.xl),
                  const _MisSolicitudes(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Formulario extends StatelessWidget {
  const _Formulario({required this.state});

  final SolicitarUnidadState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<SolicitarUnidadBloc>();

    if (state.cargandoProyectos) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Elige cómo quieres vincularte y la unidad que solicitas. '
          'El administrador del proyecto revisará tu solicitud.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Tipo de vínculo', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<TipoVinculoRegistro>(
          segments: const [
            ButtonSegment(
              value: TipoVinculoRegistro.propietario,
              label: Text('Propietario'),
              icon: Icon(Icons.home_outlined),
            ),
            ButtonSegment(
              value: TipoVinculoRegistro.arrendatario,
              label: Text('Arrendatario'),
              icon: Icon(Icons.key_outlined),
            ),
          ],
          selected: {state.tipo},
          onSelectionChanged: state.enviando
              ? null
              : (seleccion) =>
                    bloc.add(SolicitarUnidadTipoCambiado(seleccion.first)),
        ),
        if (state.tipo == TipoVinculoRegistro.arrendatario) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Solo puedes tener un arriendo activo a la vez.',
            style: theme.textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<ProyectoRegistro>(
          initialValue: state.proyecto,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Proyecto'),
          items: state.proyectos
              .map((p) => DropdownMenuItem(value: p, child: Text(p.nombre)))
              .toList(),
          onChanged: state.enviando
              ? null
              : (proyecto) {
                  if (proyecto != null) {
                    bloc.add(SolicitarUnidadProyectoCambiado(proyecto));
                  }
                },
        ),
        const SizedBox(height: AppSpacing.lg),
        if (state.cargandoUnidades)
          const LinearProgressIndicator()
        else if (state.proyecto != null && state.unidades.isEmpty)
          Text(
            'No hay unidades disponibles en este proyecto para el tipo elegido.',
            style: theme.textTheme.bodyMedium,
          )
        else
          DropdownButtonFormField<UnidadRegistro>(
            key: ValueKey('${state.proyecto?.id}-${state.tipo.name}'),
            initialValue: state.unidad,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Unidad disponible'),
            items: state.unidades
                .map((u) => DropdownMenuItem(value: u, child: Text(u.etiqueta)))
                .toList(),
            onChanged: state.enviando || state.proyecto == null
                ? null
                : (unidad) {
                    if (unidad != null) {
                      bloc.add(SolicitarUnidadUnidadCambiada(unidad));
                    }
                  },
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '¿No ves la unidad? Contacta al administrador del proyecto para que '
          'la libere.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.xl),
        FilledButton.icon(
          onPressed: state.puedeEnviar
              ? () => bloc.add(const SolicitarUnidadEnviada())
              : null,
          icon: state.enviando
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: const Text('Enviar solicitud'),
        ),
      ],
    );
  }
}

class _Enviada extends StatelessWidget {
  const _Enviada({this.mensaje});

  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(
          Icons.mark_email_read_outlined,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Solicitud enviada', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          mensaje ??
              'El administrador del proyecto debe aprobarla. Te avisaremos '
                  'por notificación.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => context.read<SolicitarUnidadBloc>().add(
                const SolicitarUnidadIniciada(),
              ),
              child: const Text('Solicitar otra'),
            ),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Volver al panel'),
            ),
          ],
        ),
      ],
    );
  }
}

class _MisSolicitudes extends StatelessWidget {
  const _MisSolicitudes();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final solicitudes = context
        .watch<MiSolicitudResidenteBloc>()
        .state
        .solicitudes
        .where((s) => s.origen == OrigenSolicitud.propietario)
        .toList();

    if (solicitudes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tus solicitudes', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final solicitud in solicitudes)
          Card(
            child: ListTile(
              leading: Icon(_icono(solicitud.estado)),
              title: Text(
                solicitud.agrupacion.isNotEmpty
                    ? '${solicitud.agrupacion} - ${solicitud.unidad}'
                    : solicitud.unidad,
              ),
              subtitle: Text(
                solicitud.estado == EstadoSolicitud.rechazada &&
                        solicitud.motivoRechazo != null
                    ? 'Rechazada: ${solicitud.motivoRechazo}'
                    : _etiqueta(solicitud.estado),
              ),
            ),
          ),
      ],
    );
  }

  static IconData _icono(EstadoSolicitud estado) => switch (estado) {
    EstadoSolicitud.pendiente => Icons.hourglass_top,
    EstadoSolicitud.aprobada => Icons.check_circle_outline,
    EstadoSolicitud.rechazada => Icons.cancel_outlined,
  };

  static String _etiqueta(EstadoSolicitud estado) => switch (estado) {
    EstadoSolicitud.pendiente => 'Pendiente de aprobación',
    EstadoSolicitud.aprobada => 'Aprobada',
    EstadoSolicitud.rechazada => 'Rechazada',
  };
}
