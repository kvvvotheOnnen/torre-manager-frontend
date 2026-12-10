import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../../../solicitudes_residente/domain/entities/solicitud_residente.dart';
import '../../../solicitudes_residente/presentation/bloc/mi_solicitud_residente_bloc.dart';
import '../bloc/solicitar_unidad_bloc.dart';

/// Un propietario solicita otra unidad, en su proyecto o en otro.
///
/// Solo se listan unidades disponibles para el tipo elegido; una unidad
/// ocupada debe liberarla primero la administración.
class SolicitarUnidadScreen extends StatefulWidget {
  const SolicitarUnidadScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<SolicitarUnidadScreen> createState() => _SolicitarUnidadScreenState();
}

class _SolicitarUnidadScreenState extends State<SolicitarUnidadScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SolicitarUnidadBloc>().add(const SolicitarUnidadIniciada());
      context.read<MiSolicitudResidenteBloc>().add(const MiSolicitudCargada());
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    });
  }

  @override
  Widget build(BuildContext context) {
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;

    return ShellFunciones(
      usuario: widget.usuario,
      funciones: funciones,
      location: GoRouterState.of(context).matchedLocation,
      titulo: 'Solicitar otra unidad',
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
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.error!)));
        },
        builder: (context, state) {
          if (state.cargandoProyectos) {
            return const Center(child: CircularProgressIndicator());
          }

          return AppContent(
            child: AppScrollView(
              children: [
                SectionHeader(
                  title: 'Solicitar otra unidad',
                  subtitle:
                      'El administrador del proyecto revisará tu solicitud',
                  trailing: StatusPill(
                    label: state.tipo == TipoVinculoRegistro.propietario
                        ? 'Propietario'
                        : 'Arrendatario',
                    color: context.palette.primary,
                    compact: true,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.enviado)
                  _Enviada(mensaje: state.mensajeExito)
                else if (state.proyectos.isEmpty)
                  AppEmptyState(
                    icon: Icons.domain_disabled_rounded,
                    title: 'No hay proyectos disponibles',
                    message:
                        state.error ??
                        'Por ahora ningún proyecto recibe solicitudes.',
                    actionLabel: 'Reintentar',
                    onAction: () => context.read<SolicitarUnidadBloc>().add(
                      const SolicitarUnidadIniciada(),
                    ),
                  )
                else
                  _Formulario(state: state),
                const SizedBox(height: AppSpacing.xl),
                const _MisSolicitudes(),
              ],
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
    final p = context.palette;
    final theme = Theme.of(context);
    final bloc = context.read<SolicitarUnidadBloc>();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: p.brand,
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(Icons.add_home_outlined, color: p.onPrimary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nueva solicitud',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Elige cómo quieres vincularte y una unidad disponible.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Tipo de vínculo', style: theme.textTheme.labelLarge),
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
              style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<ProyectoRegistro>(
            initialValue: state.proyecto,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Proyecto',
              prefixIcon: Icon(Icons.apartment_outlined),
            ),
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
            _Aviso(
              icono: Icons.info_outline,
              texto:
                  'No hay unidades disponibles en este proyecto para el tipo '
                  'elegido.',
            )
          else
            DropdownButtonFormField<UnidadRegistro>(
              key: ValueKey('${state.proyecto?.id}-${state.tipo.name}'),
              initialValue: state.unidad,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Unidad disponible',
                prefixIcon: Icon(Icons.door_front_door_outlined),
              ),
              items: state.unidades
                  .map(
                    (u) => DropdownMenuItem(value: u, child: Text(u.etiqueta)),
                  )
                  .toList(),
              onChanged: state.enviando || state.proyecto == null
                  ? null
                  : (unidad) {
                      if (unidad != null) {
                        bloc.add(SolicitarUnidadUnidadCambiada(unidad));
                      }
                    },
            ),
          const SizedBox(height: AppSpacing.md),
          const _Aviso(
            icono: Icons.help_outline_rounded,
            texto:
                '¿No ves la unidad? Contacta al administrador del proyecto '
                'para que la libere.',
          ),
          const SizedBox(height: AppSpacing.xl),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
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
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 18, color: p.inkMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            texto,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: p.inkMuted),
          ),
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
    final p = context.palette;
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.success.withValues(alpha: 0.12),
              borderRadius: AppRadii.lgAll,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 32,
              color: p.success,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Solicitud enviada',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            mensaje ??
                'El administrador del proyecto debe aprobarla. Te avisaremos '
                    'por notificación.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => context.read<SolicitarUnidadBloc>().add(
                  const SolicitarUnidadIniciada(),
                ),
                child: const Text('Solicitar otra'),
              ),
              FilledButton(
                onPressed: () => context.go(AppRoutes.dashboard),
                child: const Text('Volver al panel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MisSolicitudes extends StatelessWidget {
  const _MisSolicitudes();

  @override
  Widget build(BuildContext context) {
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
        const SectionHeader(
          title: 'Tus solicitudes',
          subtitle: 'Estado de las unidades que has solicitado',
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final solicitud in solicitudes)
          _TarjetaSolicitud(solicitud: solicitud),
      ],
    );
  }
}

class _TarjetaSolicitud extends StatelessWidget {
  const _TarjetaSolicitud({required this.solicitud});

  final SolicitudResidente solicitud;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final (etiqueta, color, icono) = switch (solicitud.estado) {
      EstadoSolicitud.pendiente => (
        'Pendiente',
        p.accent,
        Icons.hourglass_top_rounded,
      ),
      EstadoSolicitud.aprobada => (
        'Aprobada',
        p.success,
        Icons.check_circle_outline_rounded,
      ),
      EstadoSolicitud.rechazada => (
        'Rechazada',
        p.danger,
        Icons.cancel_outlined,
      ),
    };
    final unidad = solicitud.agrupacion.isNotEmpty
        ? '${solicitud.agrupacion} - ${solicitud.unidad}'
        : solicitud.unidad;
    final tipo = solicitud.tipoSolicitud == TipoSolicitud.arrendatario
        ? 'Arrendatario'
        : 'Propietario';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppRadii.mdAll,
              ),
              child: Icon(icono, color: color, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unidad,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    solicitud.estado == EstadoSolicitud.rechazada &&
                            solicitud.motivoRechazo != null
                        ? '$tipo · ${solicitud.motivoRechazo}'
                        : tipo,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(label: etiqueta, color: color, compact: true),
          ],
        ),
      ),
    );
  }
}
