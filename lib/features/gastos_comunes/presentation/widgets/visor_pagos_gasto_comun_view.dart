import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/pago_gasto_comun.dart';
import '../bloc/pagos_gasto_comun_admin_bloc.dart';

class VisorPagosGastoComunView extends StatefulWidget {
  const VisorPagosGastoComunView({super.key});

  @override
  State<VisorPagosGastoComunView> createState() =>
      _VisorPagosGastoComunViewState();
}

class _VisorPagosGastoComunViewState extends State<VisorPagosGastoComunView> {
  String? _estadoFiltro;
  String? _periodoFiltro;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PagosGastoComunAdminBloc>().add(
        const PagosGastoSolicitados(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PagosGastoComunAdminBloc, PagosGastoComunAdminState>(
      listenWhen: (previous, current) =>
          current.mensaje != null && current.mensaje != previous.mensaje,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
        context.read<PagosGastoComunAdminBloc>().add(
          const MensajePagosConsumido(),
        );
      },
      builder: (context, state) {
        if (state.cargando && state.pagos.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.tieneError && state.pagos.isEmpty) {
          return AppEmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'No pudimos cargar los pagos',
            message:
                state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<PagosGastoComunAdminBloc>().add(
              const PagosGastoSolicitados(),
            ),
          );
        }

        final periodos =
            state.pagos.map((pago) => pago.periodo).toSet().toList()
              ..sort((a, b) => b.compareTo(a));

        final visibles = state.pagos.where((pago) {
          if (_estadoFiltro != null && pago.estado != _estadoFiltro) {
            return false;
          }
          if (_periodoFiltro != null && pago.periodo != _periodoFiltro) {
            return false;
          }
          return true;
        }).toList();

        final recaudado = visibles
            .where((pago) => pago.aprobado)
            .fold(0, (total, pago) => total + pago.monto);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: 'Visor de pagos',
                    subtitle: 'Pagos aprobados y rechazados del proyecto',
                    trailing: StatusPill(
                      label: formatearPrecio(recaudado),
                      color: context.palette.success,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _chip('Todos', null),
                      _chip('Aprobados', 'aprobado'),
                      _chip('Rechazados', 'rechazado'),
                      _chip('Cancelados', 'cancelado'),
                    ],
                  ),
                  if (periodos.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String?>(
                      key: ValueKey(_periodoFiltro),
                      initialValue: _periodoFiltro,
                      decoration: const InputDecoration(labelText: 'Período'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Todos los períodos'),
                        ),
                        ...periodos.map(
                          (periodo) => DropdownMenuItem<String?>(
                            value: periodo,
                            child: Text(periodo),
                          ),
                        ),
                      ],
                      onChanged: (periodo) =>
                          setState(() => _periodoFiltro = periodo),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (visibles.isEmpty)
              const AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Sin pagos para mostrar',
                message: 'Cuando se registren pagos aparecerán aquí.',
              )
            else
              ...visibles.map((pago) => _PagoAdminCard(pago: pago)),
          ],
        );
      },
    );
  }

  Widget _chip(String label, String? estado) {
    return ChoiceChip(
      label: Text(label),
      selected: _estadoFiltro == estado,
      onSelected: (_) => setState(() => _estadoFiltro = estado),
    );
  }
}

class _PagoAdminCard extends StatelessWidget {
  const _PagoAdminCard({required this.pago});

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
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(
                    pago.aprobado
                        ? Icons.check_circle_outline_rounded
                        : pago.rechazado
                        ? Icons.cancel_outlined
                        : Icons.hourglass_empty_rounded,
                    color: color,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${pago.agrupacion ?? ''} · ${pago.unidadIdentificador}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${pago.periodoNombre} · ${pago.usuario ?? 'Sin usuario'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatearPrecio(pago.monto),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StatusPill(
                      label: pago.estado.toUpperCase(),
                      color: color,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              children: [
                _dato(
                  context,
                  'Fecha',
                  _fechaHora(pago.pagadoEn ?? pago.creadoEn),
                ),
                if (pago.authorizationCode != null)
                  _dato(context, 'Autorización', '${pago.authorizationCode}'),
                if (pago.cardLast4 != null)
                  _dato(context, 'Tarjeta', '**** ${pago.cardLast4}'),
                if (pago.paymentTypeCode != null)
                  _dato(context, 'Tipo de pago', pago.paymentTypeCode!),
                if (pago.installmentsNumber != null)
                  _dato(context, 'Cuotas', '${pago.installmentsNumber}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dato(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: context.palette.inkMuted,
          ),
        ),
        Text(value, style: theme.textTheme.bodySmall),
      ],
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
