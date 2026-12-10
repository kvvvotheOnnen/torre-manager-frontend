import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/formato_moneda.dart';
import '../utils/numeros_gasto_comun.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/configuracion_gasto_comun.dart';
import '../../domain/entities/periodo_gasto_comun.dart';
import '../../domain/entities/tarifa_clasificacion_gasto_comun.dart';
import '../bloc/configuracion_gasto_comun_bloc.dart';

class ConfiguracionGastoComunView extends StatefulWidget {
  const ConfiguracionGastoComunView({super.key});

  @override
  State<ConfiguracionGastoComunView> createState() =>
      _ConfiguracionGastoComunViewState();
}

class _ConfiguracionGastoComunViewState
    extends State<ConfiguracionGastoComunView> {
  final _formConfiguracionKey = GlobalKey<FormState>();
  final _formPeriodoKey = GlobalKey<FormState>();
  final _diaGeneracionController = TextEditingController(text: '1');
  final _diaCorteController = TextEditingController(text: '27');
  final _tasaFondoController = TextEditingController(text: '0');
  final _tasaMoraController = TextEditingController(text: '0');
  final _tarifaM3Controller = TextEditingController(text: '0');
  final _periodoController = TextEditingController();
  final _totalOrdinarioController = TextEditingController(text: '0');
  final _totalExtraordinarioController = TextEditingController(text: '0');
  final Map<String, TextEditingController> _alicuotas = {};

  ConfiguracionGastoComun? _configuracionAplicada;
  PeriodoGastoComun? _periodoAplicado;

  @override
  void initState() {
    super.initState();
    _periodoController.text = _periodoActual();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ConfiguracionGastoComunBloc>();
      final actual = bloc.state;
      setState(() {
        if (actual.configuracion != null) {
          _aplicarConfiguracion(actual.configuracion!);
        }
        if (actual.periodo != null) {
          _aplicarPeriodo(actual.periodo!);
        }
      });
      bloc.add(const ConfiguracionSolicitada());
      bloc.add(PeriodoSolicitado(_periodoController.text));
    });
  }

  @override
  void dispose() {
    _diaGeneracionController.dispose();
    _diaCorteController.dispose();
    _tasaFondoController.dispose();
    _tasaMoraController.dispose();
    _tarifaM3Controller.dispose();
    _periodoController.dispose();
    _totalOrdinarioController.dispose();
    _totalExtraordinarioController.dispose();
    for (final controller in _alicuotas.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _periodoActual() {
    final hoy = DateTime.now();
    return '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}';
  }

  void _aplicarConfiguracion(ConfiguracionGastoComun configuracion) {
    if (_configuracionAplicada == configuracion) return;
    _configuracionAplicada = configuracion;

    _diaGeneracionController.text = '${configuracion.diaGeneracion}';
    _diaCorteController.text = '${configuracion.diaCorte}';
    _tasaFondoController.text = formatearPorcentaje(
      configuracion.tasaFondoReserva * 100,
    );
    _tasaMoraController.text = formatearPorcentaje(
      configuracion.tasaInteresMora * 100,
    );
    _tarifaM3Controller.text = formatearDecimal(
      configuracion.tarifaM3AguaCaliente,
    );

    for (final tarifa in configuracion.tarifas) {
      final controller = _alicuotas.putIfAbsent(
        tarifa.clave,
        () => TextEditingController(),
      );
      controller.text = formatearPorcentaje(tarifa.alicuota * 100);
    }
  }

  void _aplicarPeriodo(PeriodoGastoComun periodo) {
    if (_periodoAplicado == periodo) return;
    _periodoAplicado = periodo;

    if (periodo.periodo.isNotEmpty) {
      _periodoController.text = periodo.periodo;
    }
    _totalOrdinarioController.text = formatearMontoClp(
      periodo.totalGastosOrdinarios,
    );
    _totalExtraordinarioController.text = formatearMontoClp(
      periodo.totalGastosExtraordinarios,
    );
  }

  double _totalAlicuotasPorcentaje() {
    final configuracion = _configuracionAplicada;
    if (configuracion == null) return 0;

    return configuracion.tarifas.fold<double>(0, (acumulado, tarifa) {
      final porcentaje = parsePorcentaje(_alicuotas[tarifa.clave]?.text) ?? 0;
      return acumulado + porcentaje * tarifa.unidades;
    });
  }

  bool _alicuotasValidas() {
    return (_totalAlicuotasPorcentaje() - 100).abs() <= 0.0001;
  }

  void _mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  void _guardarConfiguracion() {
    if (!(_formConfiguracionKey.currentState?.validate() ?? false)) return;

    final configuracion = _configuracionAplicada;
    if (configuracion == null) return;

    if (!_alicuotasValidas()) {
      _mostrarMensaje(
        'La suma de alícuotas debe ser 100% para guardar la configuración.',
      );
      return;
    }

    final tarifas = configuracion.tarifas
        .map(
          (tarifa) => (
            clasificacionId: tarifa.clasificacionId,
            alicuota:
                (parsePorcentaje(_alicuotas[tarifa.clave]?.text) ?? 0) / 100,
          ),
        )
        .toList();

    context.read<ConfiguracionGastoComunBloc>().add(
      ConfiguracionGuardada(
        diaGeneracion: int.tryParse(_diaGeneracionController.text) ?? 1,
        diaCorte: int.tryParse(_diaCorteController.text) ?? 27,
        tasaFondoReserva:
            (parsePorcentaje(_tasaFondoController.text) ?? 0) / 100,
        tasaInteresMora: (parsePorcentaje(_tasaMoraController.text) ?? 0) / 100,
        tarifaM3AguaCaliente: parseDecimal(_tarifaM3Controller.text) ?? 0,
        tarifas: tarifas,
      ),
    );
  }

  void _guardarPeriodo() {
    if (!(_formPeriodoKey.currentState?.validate() ?? false)) return;

    final totalOrdinario = parseMontoClp(_totalOrdinarioController.text);
    final totalExtraordinario = parseMontoClp(
      _totalExtraordinarioController.text,
    );

    if (totalOrdinario == null || totalExtraordinario == null) {
      _mostrarMensaje('Ingresa montos válidos para el período.');
      return;
    }

    context.read<ConfiguracionGastoComunBloc>().add(
      PeriodoGuardado(
        periodo: _periodoController.text.trim(),
        totalGastosOrdinarios: totalOrdinario,
        totalGastosExtraordinarios: totalExtraordinario,
      ),
    );
  }

  void _cargarPeriodo() {
    final periodo = _periodoController.text.trim();
    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(periodo)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usa el formato YYYY-MM para el período.'),
        ),
      );
      return;
    }

    context.read<ConfiguracionGastoComunBloc>().add(PeriodoSolicitado(periodo));
  }

  Future<void> _generar() async {
    final periodo = _periodoController.text.trim();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Generar boletas'),
        content: Text(
          'Se generarán las boletas del período $periodo y se notificará a los '
          'residentes. Esta acción no duplica boletas ya generadas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Generar'),
          ),
        ],
      ),
    );

    if (confirmado == true && mounted) {
      context.read<ConfiguracionGastoComunBloc>().add(
        GeneracionSolicitada(periodo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      ConfiguracionGastoComunBloc,
      ConfiguracionGastoComunState
    >(
      listenWhen: (previous, current) =>
          previous.configuracion != current.configuracion ||
          previous.periodo != current.periodo ||
          previous.mensaje != current.mensaje,
      listener: (context, state) {
        if (state.configuracion != null) {
          _aplicarConfiguracion(state.configuracion!);
        }
        if (state.periodo != null) {
          _aplicarPeriodo(state.periodo!);
        }
        final mensaje = state.mensaje;
        if (mensaje != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(mensaje)));
          context.read<ConfiguracionGastoComunBloc>().add(
            const MensajeConfiguracionConsumido(),
          );
        }
      },
      builder: (context, state) {
        final configuracion = state.configuracion;

        if (state.status == ConfiguracionGastoComunStatus.error &&
            configuracion == null) {
          return AppEmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'No pudimos cargar la configuración',
            message:
                state.mensaje ?? 'Revisa tu conexión e inténtalo de nuevo.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<ConfiguracionGastoComunBloc>().add(
              const ConfiguracionSolicitada(),
            ),
          );
        }

        if (configuracion == null) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        for (final tarifa in configuracion.tarifas) {
          _alicuotas.putIfAbsent(tarifa.clave, () => TextEditingController());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _formConfiguracionKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _cardGeneral(configuracion),
                  const SizedBox(height: AppSpacing.xl),
                  _cardAlicuotas(configuracion),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Form(key: _formPeriodoKey, child: _cardPeriodo(state)),
          ],
        );
      },
    );
  }

  Widget _cardGeneral(ConfiguracionGastoComun configuracion) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Configuración general',
            subtitle: 'Parámetros permanentes del cobro',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _AyudaSeccion(
                  mensaje:
                      'Aquí defines el día del mes en que se generará el cobro '
                      'y las tasas base, como el fondo de reserva y el interés '
                      'por mora.',
                ),
                const SizedBox(width: AppSpacing.xs),
                StatusPill(
                  label: configuracion.configurada
                      ? 'CONFIGURADA'
                      : 'SIN GUARDAR',
                  color: configuracion.configurada
                      ? context.palette.success
                      : context.palette.accent,
                  compact: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<int>(
                  key: ValueKey(_diaGeneracionController.text),
                  initialValue: _diaGeneracionController.text.isEmpty
                      ? 1
                      : int.tryParse(_diaGeneracionController.text) ?? 1,
                  decoration: const InputDecoration(
                    labelText: 'Día de generación',
                    helperText: 'Entre 1 y 28',
                  ),
                  items: List.generate(
                    28,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('Día ${index + 1}'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      _diaGeneracionController.text = '$value';
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<int>(
                  key: ValueKey('corte-${_diaCorteController.text}'),
                  initialValue: int.tryParse(_diaCorteController.text) ?? 27,
                  decoration: const InputDecoration(
                    labelText: 'Día de corte del período',
                    helperText: 'Define el período de los reportes de pago',
                  ),
                  items: List.generate(
                    28,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text('Día ${index + 1}'),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      _diaCorteController.text = '$value';
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: _campoPorcentaje(
                  controller: _tasaFondoController,
                  label: 'Fondo de reserva',
                ),
              ),
              SizedBox(
                width: 220,
                child: _campoPorcentaje(
                  controller: _tasaMoraController,
                  label: 'Interés por mora',
                ),
              ),
              SizedBox(
                width: 220,
                child: TextFormField(
                  controller: _tarifaM3Controller,
                  decoration: const InputDecoration(
                    labelText: 'Tarifa m³ agua caliente',
                    prefixText: r'$ ',
                    helperText: 'Ej: 1500,50',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  validator: (value) {
                    final numero = parseDecimal(value);
                    if (numero == null) {
                      return 'Usa un número válido.';
                    }
                    if (numero < 0) return 'No puede ser negativo.';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _guardarConfiguracion,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Guardar configuración'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardAlicuotas(ConfiguracionGastoComun configuracion) {
    final p = context.palette;
    final totalPorcentaje = _totalAlicuotasPorcentaje();
    final valido = (totalPorcentaje - 100).abs() <= 0.0001;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Alícuotas por tipo de unidad',
            subtitle:
                'Porcentaje de prorrateo por unidad de cada clasificación',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _AyudaSeccion(
                  mensaje:
                      'Aquí asignas el porcentaje de prorrateo por unidad a '
                      'cada tipo de departamento. La suma ponderada debe ser '
                      '100% para poder generar boletas.',
                ),
                const SizedBox(width: AppSpacing.xs),
                StatusPill(
                  label:
                      '${totalPorcentaje.toStringAsFixed(2).replaceAll('.', ',')}%',
                  color: valido ? p.success : p.danger,
                  compact: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...configuracion.tarifas.map(_filaAlicuota),
          const SizedBox(height: AppSpacing.md),
          Text(
            valido
                ? 'La suma de alícuotas es 100%. Puedes generar boletas.'
                : 'La suma debe ser 100% para poder generar boletas.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: valido ? p.success : p.danger),
          ),
        ],
      ),
    );
  }

  Widget _filaAlicuota(TarifaClasificacionGastoComun tarifa) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tarifa.nombre),
                Text(
                  '${tarifa.unidades} unidad(es)',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.palette.inkMuted),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 140,
            child: _campoPorcentaje(
              key: ValueKey('alicuota-${tarifa.clave}'),
              controller: _alicuotas[tarifa.clave],
              label: 'Alícuota',
              onChanged: () => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardPeriodo(ConfiguracionGastoComunState state) {
    final periodo = state.periodo;
    final p = context.palette;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Período mensual',
            subtitle: 'Totales que se usarán para generar las boletas',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _AyudaSeccion(
                  mensaje:
                      'Aquí eliges el mes, ingresas los gastos ordinarios y '
                      'extraordinarios, guardas los totales y generas las '
                      'boletas del período.',
                ),
                if (periodo != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  StatusPill(
                    label: periodo.generado ? 'GENERADO' : 'BORRADOR',
                    color: periodo.generado ? p.success : p.accent,
                    compact: true,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 200,
                child: TextFormField(
                  controller: _periodoController,
                  decoration: const InputDecoration(
                    labelText: 'Período',
                    hintText: '2026-12',
                  ),
                  validator: (value) {
                    if (!RegExp(r'^\d{4}-(0[1-9]|1[0-2])$')
                        .hasMatch(value?.trim() ?? '')) {
                      return 'Usa YYYY-MM.';
                    }
                    return null;
                  },
                ),
              ),
              OutlinedButton.icon(
                onPressed: state.cargandoPeriodo ? null : _cargarPeriodo,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Cargar período'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 240,
                child: TextFormField(
                  controller: _totalOrdinarioController,
                  decoration: const InputDecoration(
                    labelText: 'Gastos ordinarios',
                    prefixText: r'$ ',
                    hintText: 'Ej: 1.973.335',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  validator: (value) {
                    if (parseMontoClp(value) == null) {
                      return 'Ingresa un monto válido.';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 240,
                child: TextFormField(
                  controller: _totalExtraordinarioController,
                  decoration: const InputDecoration(
                    labelText: 'Gastos extraordinarios',
                    prefixText: r'$ ',
                    hintText: 'Ej: 500.000',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  validator: (value) {
                    if (parseMontoClp(value) == null) {
                      return 'Ingresa un monto válido.';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          if (periodo != null && periodo.generado) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Boletas generadas: ${periodo.boletasGeneradas}. '
              'Total ordinario: ${formatearPrecio(periodo.totalGastosOrdinarios)}.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: p.inkMuted),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (!_alicuotasValidas())
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                'Corrige la suma de alícuotas a 100% para poder generar.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.danger),
              ),
            ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: state.guardando ? null : _guardarPeriodo,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Guardar totales'),
              ),
              FilledButton.icon(
                onPressed:
                    state.generando ||
                        !_alicuotasValidas() ||
                        periodo == null ||
                        !periodo.existe ||
                        periodo.generado
                    ? null
                    : _generar,
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Generar ahora'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campoPorcentaje({
    Key? key,
    required TextEditingController? controller,
    required String label,
    VoidCallback? onChanged,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        suffixText: '%',
        hintText: 'Ej: 2,3166',
        helperText: 'Usa coma o punto',
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      onChanged: onChanged == null ? null : (_) => onChanged(),
      validator: (value) {
        final numero = parsePorcentaje(value);
        if (numero == null) {
          return 'Usa un número válido. Ej: 2,3166.';
        }
        return null;
      },
    );
  }
}

class _AyudaSeccion extends StatelessWidget {
  const _AyudaSeccion({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: mensaje,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 6),
      preferBelow: false,
      child: Semantics(
        button: true,
        label: 'Ayuda',
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(
            Icons.help_outline_rounded,
            size: 18,
            color: context.palette.inkMuted,
          ),
        ),
      ),
    );
  }
}
