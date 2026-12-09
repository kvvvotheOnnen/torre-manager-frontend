import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../../domain/entities/estado_dia.dart';
import '../utils/fecha_reserva.dart';
import 'estado_reserva_visual.dart';

class CalendarioReservaView extends StatelessWidget {
  const CalendarioReservaView({
    super.key,
    required this.calendario,
    required this.espacios,
    required this.anio,
    required this.mes,
    required this.cargando,
    required this.puedeSolicitar,
    required this.onMesMovido,
    required this.onPeriodoCambiado,
    required this.onDiaDisponible,
    required this.onDiaReservado,
    this.onEspacioCambiado,
    this.modoBloqueo = false,
    this.onDiaBloquear,
    this.onDiaDesbloquear,
  });

  final CalendarioEspacio? calendario;
  final List<EspacioReservable> espacios;
  final int anio;
  final int mes;
  final bool cargando;
  final bool puedeSolicitar;
  final ValueChanged<EspacioReservable>? onEspacioCambiado;
  final ValueChanged<int> onMesMovido;
  final void Function(int anio, int mes) onPeriodoCambiado;
  final ValueChanged<DateTime> onDiaDisponible;
  final ValueChanged<DiaCalendario> onDiaReservado;
  final bool modoBloqueo;
  final ValueChanged<DateTime>? onDiaBloquear;
  final ValueChanged<DiaCalendario>? onDiaDesbloquear;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final datos = calendario;
    final periodoActual =
        datos != null && datos.anio == anio && datos.mes == mes;
    final espacio = datos?.espacio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SelectorEspacio(
                    espacio: espacio,
                    espacios: espacios,
                    onChanged: onEspacioCambiado,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Reserva por día completo',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: p.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonalIcon(
              onPressed: puedeSolicitar
                  ? () => onPeriodoCambiado(
                      DateTime.now().year,
                      DateTime.now().month,
                    )
                  : null,
              icon: const Icon(Icons.today_rounded, size: 18),
              label: const Text('Hoy'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _BotonPeriodo(
              icono: Icons.chevron_left_rounded,
              tooltip: 'Mes anterior',
              onPressed: () => onMesMovido(-1),
            ),
            _SelectorMes(
              mes: mes,
              onChanged: (valor) => onPeriodoCambiado(anio, valor),
            ),
            _SelectorAnio(
              anio: anio,
              onChanged: (valor) => onPeriodoCambiado(valor, mes),
            ),
            _BotonPeriodo(
              icono: Icons.chevron_right_rounded,
              tooltip: 'Mes siguiente',
              onPressed: () => onMesMovido(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (cargando || !periodoActual)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          _GrillaCalendario(
            calendario: datos,
            puedeSolicitar: puedeSolicitar,
            modoBloqueo: modoBloqueo,
            onDiaDisponible: onDiaDisponible,
            onDiaReservado: onDiaReservado,
            onDiaBloquear: onDiaBloquear,
            onDiaDesbloquear: onDiaDesbloquear,
          ),
        const SizedBox(height: AppSpacing.lg),
        const LeyendaCalendario(),
        if (puedeSolicitar) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Toca un día disponible para solicitar la reserva.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: p.inkMuted),
          ),
        ],
      ],
    );
  }
}

class _SelectorEspacio extends StatelessWidget {
  const _SelectorEspacio({
    required this.espacio,
    required this.espacios,
    this.onChanged,
  });

  final EspacioReservable? espacio;
  final List<EspacioReservable> espacios;
  final ValueChanged<EspacioReservable>? onChanged;

  @override
  Widget build(BuildContext context) {
    final actual = espacio;
    if (actual == null) {
      return Text(
        'Calendario',
        style: Theme.of(context).textTheme.headlineSmall,
      );
    }

    final puedeCambiar =
        espacios.length > 1 &&
        onChanged != null &&
        espacios.any((item) => item.id == actual.id);

    if (!puedeCambiar) {
      return Text(
        actual.nombre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.headlineSmall,
      );
    }

    final valorActual = espacios.firstWhere((item) => item.id == actual.id);

    return DropdownButtonHideUnderline(
      child: DropdownButton<EspacioReservable>(
        value: valorActual,
        isExpanded: true,
        isDense: true,
        borderRadius: AppRadii.mdAll,
        style: Theme.of(context).textTheme.headlineSmall,
        icon: const Icon(Icons.expand_more_rounded),
        items: [
          for (final item in espacios)
            DropdownMenuItem(
              value: item,
              child: Text(
                item.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (seleccionado) {
          if (seleccionado != null && seleccionado.id != valorActual.id) {
            onChanged!(seleccionado);
          }
        },
      ),
    );
  }
}

class _BotonPeriodo extends StatelessWidget {
  const _BotonPeriodo({
    required this.icono,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icono;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icono),
    );
  }
}

class _SelectorMes extends StatelessWidget {
  const _SelectorMes({required this.mes, required this.onChanged});

  final int mes;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _ContenedorSelector(
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: mes,
          isDense: true,
          borderRadius: AppRadii.mdAll,
          items: [
            for (var valor = 1; valor <= 12; valor++)
              DropdownMenuItem(
                value: valor,
                child: Text(nombreMesReserva(valor)),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (valor) {
                  if (valor != null) onChanged!(valor);
                },
        ),
      ),
    );
  }
}

class _SelectorAnio extends StatelessWidget {
  const _SelectorAnio({required this.anio, required this.onChanged});

  final int anio;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final actual = DateTime.now().year;
    final anios = <int>{
      for (var y = actual - 1; y <= actual + 2; y++) y,
      anio,
    }.toList()..sort();

    return _ContenedorSelector(
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: anio,
          isDense: true,
          borderRadius: AppRadii.mdAll,
          items: [
            for (final valor in anios)
              DropdownMenuItem(value: valor, child: Text('$valor')),
          ],
          onChanged: onChanged == null
              ? null
              : (valor) {
                  if (valor != null) onChanged!(valor);
                },
        ),
      ),
    );
  }
}

class _ContenedorSelector extends StatelessWidget {
  const _ContenedorSelector({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: p.border),
      ),
      child: child,
    );
  }
}

class _GrillaCalendario extends StatelessWidget {
  const _GrillaCalendario({
    required this.calendario,
    required this.puedeSolicitar,
    required this.modoBloqueo,
    required this.onDiaDisponible,
    required this.onDiaReservado,
    this.onDiaBloquear,
    this.onDiaDesbloquear,
  });

  final CalendarioEspacio calendario;
  final bool puedeSolicitar;
  final bool modoBloqueo;
  final ValueChanged<DateTime> onDiaDisponible;
  final ValueChanged<DiaCalendario> onDiaReservado;
  final ValueChanged<DateTime>? onDiaBloquear;
  final ValueChanged<DiaCalendario>? onDiaDesbloquear;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final porDia = {for (final dia in calendario.dias) dia.fecha.day: dia};
    final totalDias = diasDelMes(calendario.anio, calendario.mes);
    final vacios = espaciosAntesDelMes(calendario.anio, calendario.mes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final dia in diasSemanaReserva)
              Expanded(
                child: Center(
                  child: Text(
                    dia,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: p.inkMuted, letterSpacing: 1),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            const separacion = AppSpacing.sm;
            final ancho = (constraints.maxWidth - separacion * 6) / 7;
            final alto = ancho < 64 ? 64.0 : ancho;
            final dias = <Widget>[
              for (var i = 0; i < vacios; i++)
                SizedBox(width: ancho, height: alto),
              for (var dia = 1; dia <= totalDias; dia++)
                _CeldaDia(
                  dia: porDia[dia],
                  ancho: ancho,
                  alto: alto,
                  puedeSolicitar: puedeSolicitar,
                  modoBloqueo: modoBloqueo,
                  onDisponible: onDiaDisponible,
                  onReservado: onDiaReservado,
                  onBloquear: onDiaBloquear,
                  onDesbloquear: onDiaDesbloquear,
                ),
            ];

            return Wrap(
              spacing: separacion,
              runSpacing: separacion,
              children: dias,
            );
          },
        ),
      ],
    );
  }
}

class _CeldaDia extends StatelessWidget {
  const _CeldaDia({
    required this.dia,
    required this.ancho,
    required this.alto,
    required this.puedeSolicitar,
    required this.modoBloqueo,
    required this.onDisponible,
    required this.onReservado,
    this.onBloquear,
    this.onDesbloquear,
  });

  final DiaCalendario? dia;
  final double ancho;
  final double alto;
  final bool puedeSolicitar;
  final bool modoBloqueo;
  final ValueChanged<DateTime> onDisponible;
  final ValueChanged<DiaCalendario> onReservado;
  final ValueChanged<DateTime>? onBloquear;
  final ValueChanged<DiaCalendario>? onDesbloquear;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dato = dia;

    if (dato == null) {
      return SizedBox(width: ancho, height: alto);
    }

    final disponible = dato.estado == EstadoDia.disponible;
    final color = disponible
        ? p.surfaceAlt
        : colorEstadoDia(context, dato.estado);
    final texto = disponible ? p.ink : Colors.white;
    final borde = disponible
        ? p.border
        : colorEstadoDia(context, dato.estado).withValues(alpha: 0.7);

    final accion = disponible
        ? (modoBloqueo && onBloquear != null
              ? () => onBloquear!(dato.fecha)
              : (puedeSolicitar ? () => onDisponible(dato.fecha) : null))
        : (dato.estado == EstadoDia.bloqueado &&
                  modoBloqueo &&
                  onDesbloquear != null
              ? () => onDesbloquear!(dato)
              : (dato.reserva == null ? null : () => onReservado(dato)));

    final ocultarDetalle =
        dato.estado == EstadoDia.pasado ||
        (dato.estado == EstadoDia.bloqueado && !modoBloqueo);

    return Semantics(
      button: accion != null,
      label:
          '${dato.fecha.day} de ${nombreMesReserva(dato.fecha.month)}: '
          '${dato.estado.etiqueta}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: accion,
          borderRadius: AppRadii.mdAll,
          child: Ink(
            width: ancho,
            height: alto,
            decoration: BoxDecoration(
              color: color.withValues(alpha: disponible ? 1 : 0.9),
              borderRadius: AppRadii.mdAll,
              border: Border.all(color: borde),
            ),
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${dato.fecha.day}',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: texto, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    if (!disponible && !ocultarDetalle)
                      Icon(
                        iconoEstadoDia(dato.estado),
                        size: 15,
                        color: Colors.white,
                      ),
                  ],
                ),
                const Spacer(),
                if (!disponible && !ocultarDetalle)
                  Text(
                    dato.estado == EstadoDia.propio
                        ? 'Tu reserva'
                        : dato.estado == EstadoDia.pendiente
                        ? 'Pendiente'
                        : dato.estado == EstadoDia.bloqueado
                        ? 'Bloqueado'
                        : 'Ocupado',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: Colors.white, fontSize: 9),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
