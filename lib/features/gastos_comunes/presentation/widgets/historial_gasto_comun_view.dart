import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/cambio_campo_gasto_comun.dart';
import '../../domain/entities/cambio_gasto_comun.dart';
import '../bloc/configuracion_gasto_comun_bloc.dart';
import '../utils/numeros_gasto_comun.dart';

class HistorialGastoComunView extends StatefulWidget {
  const HistorialGastoComunView({super.key});

  @override
  State<HistorialGastoComunView> createState() =>
      _HistorialGastoComunViewState();
}

class _HistorialGastoComunViewState extends State<HistorialGastoComunView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ConfiguracionGastoComunBloc>().add(
        const HistorialSolicitado(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      ConfiguracionGastoComunBloc,
      ConfiguracionGastoComunState
    >(
      builder: (context, state) {
        if (state.cargandoHistorial && state.historial.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.historial.isEmpty) {
          return AppEmptyState(
            icon: Icons.history_rounded,
            title: 'Sin cambios registrados',
            message:
                'Cuando guardes la configuración o los totales del período, '
                'el cambio aparecerá aquí.',
            actionLabel: 'Actualizar',
            onAction: () => context.read<ConfiguracionGastoComunBloc>().add(
              const HistorialSolicitado(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: state.historial
              .map((cambio) => _TarjetaCambio(cambio: cambio))
              .toList(),
        );
      },
    );
  }
}

class _TarjetaCambio extends StatefulWidget {
  const _TarjetaCambio({required this.cambio});

  final CambioGastoComun cambio;

  @override
  State<_TarjetaCambio> createState() => _TarjetaCambioState();
}

class _TarjetaCambioState extends State<_TarjetaCambio> {
  bool _expandido = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final cambio = widget.cambio;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(color: p.border),
                  ),
                  child: Icon(
                    cambio.tipo == 'periodo'
                        ? Icons.receipt_long_outlined
                        : Icons.tune_rounded,
                    color: p.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cambio.resumen,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${cambio.usuario ?? 'Sistema'} · ${_fechaHora(cambio.creadoEn)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (cambio.cambios.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _expandido = !_expandido),
                  icon: Icon(
                    _expandido
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text('Ver cambios (${cambio.cambios.length})'),
                ),
              ),
              if (_expandido)
                ...cambio.cambios.map(
                  (detalle) => _CambioDetalleFila(cambio: detalle),
                ),
            ],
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

class _CambioDetalleFila extends StatelessWidget {
  const _CambioDetalleFila({required this.cambio});

  final CambioCampoGastoComun cambio;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cambio.etiqueta,
            style: theme.textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _formatear(cambio.antes),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: p.inkMuted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 14, color: p.inkMuted),
              Text(
                _formatear(cambio.despues),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatear(Object? valor) {
    if (valor == null) return 'Sin configurar';

    switch (cambio.formato) {
      case 'porcentaje':
        return '${formatearPorcentaje(_double(valor))}%';
      case 'monto':
        return formatearPrecio(_int(valor));
      case 'monto_decimal':
        return '\$ ${formatearDecimal(_double(valor), maxDecimales: 2)}';
      case 'entero':
        return '$valor';
      default:
        return '$valor';
    }
  }

  double _double(Object valor) {
    if (valor is num) return valor.toDouble();
    return double.tryParse('$valor') ?? 0;
  }

  int _int(Object valor) {
    if (valor is num) return valor.toInt();
    return int.tryParse('$valor') ?? 0;
  }
}
