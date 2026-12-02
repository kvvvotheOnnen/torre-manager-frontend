import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/reserva.dart';
import '../utils/fecha_reserva.dart';
import 'estado_reserva_visual.dart';

/// Resumen mensual de las solicitudes de reserva.
///
/// Se usa en la vista de gestión para que administradores y conserjes tengan
/// una lectura rápida del mes sin salir de la bandeja de solicitudes.
class MiniCalendarioSolicitudes extends StatelessWidget {
  const MiniCalendarioSolicitudes({
    super.key,
    required this.reservas,
    required this.mes,
    required this.onMesMovido,
  });

  final List<Reserva> reservas;
  final DateTime mes;
  final ValueChanged<int> onMesMovido;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final porFecha = <String, List<Reserva>>{};
    for (final reserva in reservas) {
      porFecha.putIfAbsent(fechaApi(reserva.fecha), () => []).add(reserva);
    }

    final dias = diasDelMes(mes.year, mes.month);
    final celdasVacias = espaciosAntesDelMes(mes.year, mes.month);
    final totalCeldas = ((celdasVacias + dias + 6) ~/ 7) * 7;
    final semanas = totalCeldas ~/ 7;
    final hoy = DateTime.now();

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CabeceraCalendario(mes: mes, onMesMovido: onMesMovido),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final dia in diasSemanaReserva)
                Expanded(
                  child: Center(
                    child: Text(
                      dia,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: p.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var semana = 0; semana < semanas; semana++)
            Row(
              children: [
                for (var columna = 0; columna < 7; columna++)
                  Expanded(
                    child: _construirCelda(
                      context,
                      indice: semana * 7 + columna,
                      celdasVacias: celdasVacias,
                      dias: dias,
                      porFecha: porFecha,
                      hoy: hoy,
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          const _LeyendaSolicitudes(),
        ],
      ),
    );
  }

  Widget _construirCelda(
    BuildContext context, {
    required int indice,
    required int celdasVacias,
    required int dias,
    required Map<String, List<Reserva>> porFecha,
    required DateTime hoy,
  }) {
    final dia = indice - celdasVacias + 1;
    if (dia < 1 || dia > dias) {
      return const SizedBox(height: 42);
    }

    final p = context.palette;
    final fecha = DateTime(mes.year, mes.month, dia);
    final reservasDia = porFecha[fechaApi(fecha)] ?? const <Reserva>[];
    final estados = EstadoReserva.values
        .where((estado) => reservasDia.any((reserva) => reserva.estado == estado))
        .toList(growable: false);
    final color = estados.isEmpty
        ? null
        : colorEstadoReserva(context, estados.first);
    final esHoy =
        hoy.year == fecha.year && hoy.month == fecha.month && hoy.day == fecha.day;

    return Container(
      height: 42,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color:
            color?.withValues(alpha: 0.12) ??
            p.surfaceAlt.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: esHoy
              ? p.primary
              : (color?.withValues(alpha: 0.35) ?? Colors.transparent),
          width: esHoy ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$dia',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: estados.isEmpty ? p.inkMuted : p.ink,
              fontWeight: esHoy ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          if (estados.isNotEmpty) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final estado in estados)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: colorEstadoReserva(context, estado),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CabeceraCalendario extends StatelessWidget {
  const _CabeceraCalendario({required this.mes, required this.onMesMovido});

  final DateTime mes;
  final ValueChanged<int> onMesMovido;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final titulo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Calendario de solicitudes',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 2),
        Text(
          'Resumen de reservas del mes',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: p.inkMuted),
        ),
      ],
    );

    final controles = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Mes anterior',
          onPressed: () => onMesMovido(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          '${nombreMesReserva(mes.month)} ${mes.year}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        IconButton(
          tooltip: 'Mes siguiente',
          onPressed: () => onMesMovido(1),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 430) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titulo,
              const SizedBox(height: AppSpacing.xs),
              Align(alignment: Alignment.centerRight, child: controles),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: titulo),
            controles,
          ],
        );
      },
    );
  }
}

class _LeyendaSolicitudes extends StatelessWidget {
  const _LeyendaSolicitudes();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final estado in EstadoReserva.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colorEstadoReserva(context, estado),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                estado.etiqueta,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: context.palette.inkMuted,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
