import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/app_content.dart';
import '../../../../core/widgets/app_scroll_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../../auth/domain/entities/usuario.dart';
import '../../../dashboard/presentation/bloc/funciones_dashboard_bloc.dart';
import '../../../dashboard/presentation/widgets/shell_funciones.dart';
import '../../domain/entities/boleta_gasto_comun.dart';
import '../../domain/entities/estado_cuenta_gasto_comun.dart';
import '../../domain/entities/pago_gasto_comun.dart';
import '../bloc/boletas_gasto_comun_bloc.dart';

class MisGastosComunesScreen extends StatefulWidget {
  const MisGastosComunesScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<MisGastosComunesScreen> createState() => _MisGastosComunesScreenState();
}

class _MisGastosComunesScreenState extends State<MisGastosComunesScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BoletasGastoComunBloc>().add(const BoletasSolicitadas());
      context.read<FuncionesDashboardBloc>().add(const FuncionesSolicitadas());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<BoletasGastoComunBloc>().add(const BoletasSolicitadas());
    }
  }

  Future<void> _abrirWebpay(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      _mensaje('No se pudo abrir el portal de pago.');
      return;
    }

    final abierto = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!abierto) {
      _mensaje('No se pudo abrir el portal de pago.');
    }
  }

  void _mensaje(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final funciones = context.watch<FuncionesDashboardBloc>().state.funciones;

    return ShellFunciones(
      usuario: widget.usuario,
      funciones: funciones,
      location: GoRouterState.of(context).matchedLocation,
      titulo: 'Gastos comunes',
      body: BlocConsumer<BoletasGastoComunBloc, BoletasGastoComunState>(
        listenWhen: (previous, current) =>
            current.mensaje != previous.mensaje ||
            current.redirectUrl != previous.redirectUrl,
        listener: (context, state) {
          final redirectUrl = state.redirectUrl;
          if (redirectUrl != null) {
            context.read<BoletasGastoComunBloc>().add(
              const PagoRedireccionConsumida(),
            );
            _abrirWebpay(redirectUrl);
          }

          final mensaje = state.mensaje;
          if (mensaje != null) {
            _mensaje(mensaje);
            context.read<BoletasGastoComunBloc>().add(
              const MensajeBoletasConsumido(),
            );
          }
        },
        builder: (context, state) {
          if (state.cargando && state.estadoCuenta == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.tieneError && state.estadoCuenta == null) {
            return Center(
              child: AppEmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'No pudimos cargar tus gastos comunes',
                message:
                    state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
                actionLabel: 'Reintentar',
                onAction: () => context.read<BoletasGastoComunBloc>().add(
                  const BoletasSolicitadas(),
                ),
              ),
            );
          }

          final estado = state.estadoCuenta;

          if (estado == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return AppContent(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<BoletasGastoComunBloc>().add(
                  const BoletasSolicitadas(),
                );
              },
              child: AppScrollView(
                children: [
                  SectionHeader(
                    title: 'Mis gastos comunes',
                    subtitle:
                        'Boletas, pagos y estado de cuenta de tus unidades',
                    trailing: StatusPill(
                      label: '${estado.boletas.length} boleta(s)',
                      color: context.palette.primary,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ResumenEstadoCuenta(estado: estado),
                  const SizedBox(height: AppSpacing.lg),
                  _EstadoCuentaAlertas(estado: estado),
                  if (estado.pagos.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _PagosRealizados(pagos: estado.pagos),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'Boletas',
                    subtitle: 'Historial mensual de tus unidades',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (estado.boletas.isEmpty)
                    const AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Sin gastos comunes disponibles',
                      message:
                          'Cuando la administración genere la boleta del mes, '
                          'aparecerá aquí.',
                    )
                  else
                    ...estado.boletas.map(
                      (boleta) => _TarjetaBoleta(
                        boleta: boleta,
                        pagando: state.pagandoBoletaId == boleta.id,
                        onTap: () => _mostrarDetalle(context, boleta),
                        onPagar: boleta.estado == 'pendiente'
                            ? () => _iniciarPago(context, boleta)
                            : null,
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

  Future<void> _iniciarPago(BuildContext context, BoletaGastoComun boleta) async {
    if (!boleta.tieneMulta) {
      context.read<BoletasGastoComunBloc>().add(PagoSolicitado(boleta.id));
      return;
    }

    final incluirMultas = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pagar gasto común'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FilaPago(
              etiqueta: 'Gasto común',
              monto: boleta.totalAPagar,
            ),
            _FilaPago(
              etiqueta: 'Multa',
              monto: boleta.montoMultas,
            ),
            const Divider(),
            _FilaPago(
              etiqueta: 'Total gasto + multa',
              monto: boleta.totalConMultas,
              destacado: true,
            ),
            if (!boleta.puedePagarSoloGasto) ...[
              const SizedBox(height: 12),
              Text(
                'La multa es obligatoria desde la cuarta boleta: debes pagar '
                'el gasto común junto con la multa.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          if (boleta.puedePagarSoloGasto)
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Pagar solo gasto'),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pagar gasto + multa'),
          ),
        ],
      ),
    );

    if (incluirMultas == null || !context.mounted) return;

    context.read<BoletasGastoComunBloc>().add(
      PagoSolicitado(boleta.id, incluirMultas: incluirMultas),
    );
  }

  void _mostrarDetalle(BuildContext context, BoletaGastoComun boleta) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _DetalleBoleta(boleta: boleta),
    );
  }
}

class _ResumenEstadoCuenta extends StatelessWidget {
  const _ResumenEstadoCuenta({required this.estado});

  final EstadoCuentaGastoComun estado;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        final ancho =
            (constraints.maxWidth - AppSpacing.md * (columnas - 1)) / columnas;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: ancho,
              child: _MiniMetrica(
                label: 'Total pendiente',
                value: formatearPrecio(estado.totalPendiente),
                icon: Icons.pending_actions_rounded,
                color: context.palette.accent,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _MiniMetrica(
                label: 'Total pagado',
                value: formatearPrecio(estado.totalPagado),
                icon: Icons.check_circle_outline_rounded,
                color: context.palette.success,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _MiniMetrica(
                label: 'Multas',
                value: formatearPrecio(estado.multasTotal),
                icon: Icons.gavel_rounded,
                color: estado.tieneMultas
                    ? context.palette.danger
                    : context.palette.success,
              ),
            ),
            SizedBox(
              width: ancho,
              child: _MiniMetrica(
                label: 'Atrasos',
                value: formatearPrecio(estado.atrasosTotal),
                icon: Icons.schedule_rounded,
                color: estado.tieneAtrasos
                    ? context.palette.danger
                    : context.palette.success,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MiniMetrica extends StatelessWidget {
  const _MiniMetrica({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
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
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoCuentaAlertas extends StatelessWidget {
  const _EstadoCuentaAlertas({required this.estado});

  final EstadoCuentaGastoComun estado;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tarjetas = [
          _AlertaCard(
            titulo: 'Multas',
            mensaje: estado.tieneMultas
                ? '${formatearPrecio(estado.multasTotal)} en multas registradas.'
                : 'Sin multas registradas.',
            detalle: estado.multasDetalle
                .map((multa) => '• ${multa.descripcion} (${multa.periodo})')
                .join('\n'),
            positivo: !estado.tieneMultas,
            icon: Icons.gavel_rounded,
          ),
          _AlertaCard(
            titulo: 'Atrasos',
            mensaje: estado.tieneAtrasos
                ? '${estado.atrasos.length} boleta(s) atrasada(s) por ${formatearPrecio(estado.atrasosTotal)}.'
                : 'Sin atrasos de ciclos anteriores.',
            detalle: estado.atrasos
                .map(
                  (boleta) =>
                      '• ${boleta.periodoNombre}: ${formatearPrecio(boleta.totalAPagar)}',
                )
                .join('\n'),
            positivo: !estado.tieneAtrasos,
            icon: Icons.schedule_rounded,
          ),
        ];

        if (constraints.maxWidth >= 800) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: tarjetas[0]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: tarjetas[1]),
            ],
          );
        }

        return Column(
          children: [
            tarjetas[0],
            const SizedBox(height: AppSpacing.md),
            tarjetas[1],
          ],
        );
      },
    );
  }
}

class _AlertaCard extends StatelessWidget {
  const _AlertaCard({
    required this.titulo,
    required this.mensaje,
    required this.detalle,
    required this.positivo,
    required this.icon,
  });

  final String titulo;
  final String mensaje;
  final String detalle;
  final bool positivo;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = positivo ? p.success : p.danger;
    final theme = Theme.of(context);

    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mensaje,
                  style: theme.textTheme.bodyMedium?.copyWith(color: color),
                ),
                if (detalle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    detalle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PagosRealizados extends StatelessWidget {
  const _PagosRealizados({required this.pagos});

  final List<PagoGastoComun> pagos;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(
          title: 'Pagos realizados',
          subtitle: 'Últimos intentos y pagos confirmados',
        ),
        const SizedBox(height: AppSpacing.sm),
        ...pagos.map((pago) => _PagoCard(pago: pago)),
      ],
    );
  }
}

class _PagoCard extends StatelessWidget {
  const _PagoCard({required this.pago});

  final PagoGastoComun pago;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = pago.aprobado
        ? p.success
        : pago.rechazado
        ? p.danger
        : p.accent;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              pago.aprobado
                  ? Icons.check_circle_outline_rounded
                  : pago.rechazado
                  ? Icons.cancel_outlined
                  : Icons.hourglass_empty_rounded,
              color: color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pago.periodoNombre} · ${pago.unidadIdentificador}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${_fechaHora(pago.pagadoEn ?? pago.creadoEn)} · ${pago.estado.toUpperCase()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatearPrecio(pago.monto),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fechaHora(DateTime? fecha) {
    if (fecha == null) return '';
    final local = fecha.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    final hora = local.hour.toString().padLeft(2, '0');
    final minuto = local.minute.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year} $hora:$minuto';
  }
}

class _TarjetaBoleta extends StatelessWidget {
  const _TarjetaBoleta({
    required this.boleta,
    required this.onTap,
    this.onPagar,
    this.pagando = false,
  });

  final BoletaGastoComun boleta;
  final VoidCallback onTap;
  final VoidCallback? onPagar;
  final bool pagando;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final pagada = boleta.estado == 'pagada';
    final mostrarConMulta =
        boleta.tieneMulta && (!pagada || boleta.multasPagadas);
    final totalMostrar = mostrarConMulta
        ? boleta.totalConMultas
        : boleta.totalAPagar;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        onTap: onTap,
        child: Column(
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
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        boleta.periodoNombre,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${boleta.agrupacion ?? ''} · ${boleta.unidadIdentificador}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatearPrecio(totalMostrar),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (boleta.tieneMulta) ...[
                      const SizedBox(height: 2),
                      Text(
                        pagada && !boleta.multasPagadas
                            ? 'Multa pendiente ${formatearPrecio(boleta.montoMultas)}'
                            : 'Gasto ${formatearPrecio(boleta.totalAPagar)} + '
                                  'multa ${formatearPrecio(boleta.montoMultas)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.danger,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    StatusPill(
                      label: boleta.estado.toUpperCase(),
                      color: pagada ? p.success : p.accent,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
            if (!pagada) ...[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: pagando ? null : onPagar,
                  icon: pagando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.credit_card_rounded, size: 18),
                  label: Text(pagando ? 'Iniciando pago...' : 'Pagar'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilaPago extends StatelessWidget {
  const _FilaPago({
    required this.etiqueta,
    required this.monto,
    this.destacado = false,
  });

  final String etiqueta;
  final int monto;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: destacado
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            formatearPrecio(monto),
            style: destacado
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DetalleBoleta extends StatelessWidget {
  const _DetalleBoleta({required this.boleta});

  final BoletaGastoComun boleta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final pagada = boleta.estado == 'pagada';
    final totalMostrar = boleta.tieneMulta && (!pagada || boleta.multasPagadas)
        ? boleta.totalConMultas
        : boleta.totalAPagar;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Gasto común ${boleta.periodoNombre}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${boleta.agrupacion ?? ''} · ${boleta.unidadIdentificador} · '
              '${boleta.clasificacion}',
              style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            _fila(context, 'Gastos ordinarios', boleta.cobroOrdinario),
            _fila(
              context,
              'Gastos extraordinarios',
              boleta.cobroExtraordinario,
            ),
            _fila(context, 'Fondo de reserva', boleta.cobroFondoReserva),
            if (boleta.cobroConsumo > 0)
              _fila(context, 'Consumo individual', boleta.cobroConsumo),
            if (boleta.montoUsoInstalaciones > 0)
              _fila(
                context,
                'Uso de instalaciones',
                boleta.montoUsoInstalaciones,
              ),
            if (boleta.montoMultas > 0)
              _fila(
                context,
                pagada && !boleta.multasPagadas ? 'Multa pendiente' : 'Multas',
                boleta.montoMultas,
              ),
            if (boleta.saldoAnterior > 0)
              _fila(context, 'Saldo anterior', boleta.saldoAnterior),
            if (boleta.interesMora > 0)
              _fila(context, 'Interés por mora', boleta.interesMora),
            const Divider(height: AppSpacing.xl),
            _fila(
              context,
              'Total a pagar',
              totalMostrar,
              destacado: true,
            ),
            if (boleta.multasObligatorias && !pagada) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'La multa es obligatoria desde la cuarta boleta.',
                style: theme.textTheme.bodySmall?.copyWith(color: p.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(
    BuildContext context,
    String etiqueta,
    int monto, {
    bool destacado = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: destacado
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            formatearPrecio(monto),
            style: destacado
                ? theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
