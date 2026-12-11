import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../dashboard/presentation/widgets/admin_secciones.dart';
import '../../../gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import '../../../notificaciones/presentation/bloc/notificaciones_bloc.dart';
import '../../../notificaciones/presentation/screens/notificaciones_screen.dart';
import '../../domain/entities/reporte_diario.dart';
import '../bloc/reportes_diarios_bloc.dart';
import '../widgets/historial_gasto_comun_unidad_view.dart';
import '../widgets/pagos_gasto_comun_reporte_view.dart';

/// Subcategorías del módulo Reportes, en el panel lateral.
enum _SeccionReportes {
  diario('Reporte diario', Icons.description_outlined),
  pagosGastoComun('Pagos de gastos comunes', Icons.payments_outlined),
  historialUnidad('Historial por unidad', Icons.history_rounded);

  const _SeccionReportes(this.titulo, this.icono);

  final String titulo;
  final IconData icono;
}

class ReportesDiariosScreen extends StatefulWidget {
  const ReportesDiariosScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<ReportesDiariosScreen> createState() => _ReportesDiariosScreenState();
}

class _ReportesDiariosScreenState extends State<ReportesDiariosScreen> {
  _SeccionReportes _seccion = _SeccionReportes.diario;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReportesDiariosBloc>().add(const ReportesSolicitados());
      final configuracion = context.read<ConfiguracionGastoComunBloc>();
      if (configuracion.state.configuracion == null) {
        configuracion.add(const ConfiguracionSolicitada());
      }
    });
  }

  Future<void> _elegirFecha(DateTime actual) async {
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: actual,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      helpText: 'Selecciona la fecha del reporte',
    );

    if (seleccionada == null || !mounted) return;

    context.read<ReportesDiariosBloc>().add(
      ReportesSolicitados(fecha: seleccionada),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = seccionesAdmin(
      context,
      location: GoRouterState.of(context).matchedLocation,
      extras: [
        AppNavSection(
          title: 'Reportes',
          subtitle: 'Tipos de reporte',
          items: _SeccionReportes.values
              .map(
                (seccion) => AppNavItem(
                  label: seccion.titulo,
                  icon: seccion.icono,
                  selected: _seccion == seccion,
                  onTap: () => setState(() => _seccion = seccion),
                ),
              )
              .toList(),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final esEscritorio = constraints.maxWidth >= 900;

        return AppShell(
          sections: sections,
          userName: widget.usuario.nombre,
          roleLabel: widget.usuario.rol.name,
          onLogout: () => context.read<AuthBloc>().add(const LogoutRequested()),
          topBar: AppTopBar(
            greeting: 'Reportes',
            avatarName: widget.usuario.nombre,
            roleLabel: widget.usuario.rol.name,
            compact: !esEscritorio,
            showThemeToggle: !esEscritorio,
            leading: IconButton(
              tooltip: 'Volver al panel',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go(AppRoutes.dashboard),
            ),
            notificationsCount: context
                .watch<NotificacionesBloc>()
                .state
                .noLeidas,
            onNotifications: () => NotificacionesDialog.mostrar(context),
            onLogout: esEscritorio
                ? null
                : () => context.read<AuthBloc>().add(const LogoutRequested()),
          ),
          body: BlocConsumer<ReportesDiariosBloc, ReportesDiariosState>(
            listenWhen: (previous, current) =>
                current.pdfDescargado != previous.pdfDescargado ||
                current.mensaje != previous.mensaje,
            listener: (context, state) {
              final pdf = state.pdfDescargado;
              if (pdf != null) {
                Printing.sharePdf(
                  bytes: pdf,
                  filename: state.nombrePdf ?? 'reporte_diario.pdf',
                );
                context.read<ReportesDiariosBloc>().add(
                  const DescargaConsumida(),
                );
              }

              final mensaje = state.mensaje;
              if (mensaje != null) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(mensaje)));
                context.read<ReportesDiariosBloc>().add(
                  const MensajeReportesConsumido(),
                );
              }
            },
            builder: (context, state) {
              if (_seccion == _SeccionReportes.historialUnidad) {
                return AppContent(
                  child: AppScrollView(
                    children: [
                      SectionHeader(
                        title: _seccion.titulo,
                        subtitle: 'Historial de gasto común de una unidad, hasta 3 años',
                        trailing: StatusPill(
                          label: 'VISTA PREVIA',
                          color: context.palette.accent,
                          compact: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const HistorialGastoComunUnidadView(),
                    ],
                  ),
                );
              }

              if (_seccion == _SeccionReportes.pagosGastoComun) {
                return AppContent(
                  child: AppScrollView(
                    children: [
                      SectionHeader(
                        title: _seccion.titulo,
                        subtitle: 'Pagos aprobados por período, según el día de corte',
                        trailing: StatusPill(
                          label: 'ADMINISTRACIÓN',
                          color: context.palette.accent,
                          compact: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const PagosGastoComunReporteView(),
                    ],
                  ),
                );
              }

              if (state.cargando && state.reportes.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.tieneError && state.reportes.isEmpty) {
                return Center(
                  child: AppEmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'No pudimos cargar los reportes',
                    message:
                        state.mensaje ??
                        'Revisa tu conexión e inténtalo de nuevo.',
                    actionLabel: 'Reintentar',
                    onAction: () => context.read<ReportesDiariosBloc>().add(
                      ReportesSolicitados(fecha: state.fecha),
                    ),
                  ),
                );
              }

              final fecha = state.fecha ?? DateTime.now();
              final hayReporteGenerado = state.reportes.any(
                (reporte) => reporte.generado,
              );
              final hoy = DateTime.now();
              final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
              final fechaDia = DateTime(fecha.year, fecha.month, fecha.day);
              final esPasado = fechaDia.isBefore(inicioHoy);

              return AppContent(
                child: AppScrollView(
                  children: [
                    SectionHeader(
                      title: 'Reporte diario',
                      subtitle:
                          'Resumen de operaciones y métricas por condominio',
                      trailing: StatusPill(
                        label: 'ADMINISTRACIÓN',
                        color: context.palette.accent,
                        compact: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      alignment: WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _elegirFecha(fecha),
                          icon: const Icon(Icons.calendar_month_outlined),
                          label: Text(_formatearFecha(fecha)),
                        ),
                        IconButton(
                          tooltip: 'Actualizar',
                          onPressed: state.cargando
                              ? null
                              : () => context.read<ReportesDiariosBloc>().add(
                                  ReportesSolicitados(fecha: fecha),
                                ),
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        TextButton.icon(
                          onPressed: () => context
                              .read<ReportesDiariosBloc>()
                              .add(ReportesSolicitados(fecha: DateTime.now())),
                          icon: const Icon(Icons.today_outlined),
                          label: const Text('Hoy'),
                        ),
                        if (esPasado && !hayReporteGenerado)
                          FilledButton.icon(
                            onPressed: state.generando
                                ? null
                                : () => context.read<ReportesDiariosBloc>().add(
                                    const ReporteGenerado(),
                                  ),
                            icon: state.generando
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.cloud_download_outlined),
                            label: Text(
                              state.generando
                                  ? 'Recuperando...'
                                  : 'Recuperar reporte',
                            ),
                          )
                        else if (!esPasado)
                          FilledButton.icon(
                            onPressed: state.descargando
                                ? null
                                : () => context.read<ReportesDiariosBloc>().add(
                                    const VistaPreviaSolicitada(),
                                  ),
                            icon: state.descargando
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.visibility_outlined),
                            label: Text(
                              state.descargando
                                  ? 'Generando vista previa...'
                                  : 'Vista previa (parcial)',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (state.reportes.isEmpty)
                      AppEmptyState(
                        icon: Icons.description_outlined,
                        title: esPasado
                            ? 'Sin reporte original'
                            : 'Sin reporte para esta fecha',
                        message: esPasado
                            ? 'No existe un reporte original para esta fecha. '
                                  'Puedes intentar recuperarlo desde el respaldo.'
                            : 'El reporte diario se genera automáticamente a las 00:10 '
                                  'del día siguiente. También puedes generarlo ahora.',
                      )
                    else
                      ...state.reportes.map(
                        (reporte) => _TarjetaReporte(
                          reporte: reporte,
                          descargando: state.descargando,
                          onDescargar: () => context
                              .read<ReportesDiariosBloc>()
                              .add(const ReporteDescargado()),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatearFecha(DateTime fecha) {
    final d = fecha.day.toString().padLeft(2, '0');
    final m = fecha.month.toString().padLeft(2, '0');
    return '$d/$m/${fecha.year}';
  }
}

class _TarjetaReporte extends StatelessWidget {
  const _TarjetaReporte({
    required this.reporte,
    required this.descargando,
    required this.onDescargar,
  });

  final ReporteDiario reporte;
  final bool descargando;
  final VoidCallback onDescargar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final color = reporte.generado
        ? p.success
        : reporte.fallido
        ? p.danger
        : p.accent;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: AppRadii.mdAll,
              ),
              child: Icon(Icons.description_outlined, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reporte del ${_fecha(reporte.fecha)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _detalle(reporte),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                  if (reporte.error != null &&
                      reporte.error!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      reporte.error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: p.danger,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: reporte.estado.toUpperCase(),
              color: color,
              compact: true,
            ),
            if (reporte.generado)
              IconButton(
                tooltip: 'Descargar PDF',
                onPressed: descargando ? null : onDescargar,
                icon: descargando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_rounded),
              ),
          ],
        ),
      ),
    );
  }

  String _detalle(ReporteDiario reporte) {
    final partes = <String>[];
    if (reporte.tamano != null) {
      partes.add('${(reporte.tamano! / 1024).toStringAsFixed(1)} KB');
    }
    if (reporte.generadoEn != null) {
      partes.add('Generado ${_fechaHora(reporte.generadoEn!)}');
    }
    return partes.isEmpty ? 'Reporte diario' : partes.join(' · ');
  }

  String _fecha(String valor) {
    final partes = valor.split('-');
    if (partes.length != 3) return valor;
    return '${partes[2]}/${partes[1]}/${partes[0]}';
  }

  String _fechaHora(DateTime fecha) {
    final local = fecha.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/${local.year} $h:$min';
  }
}
