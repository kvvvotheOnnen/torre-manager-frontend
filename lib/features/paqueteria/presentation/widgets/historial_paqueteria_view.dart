import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/historial_paqueteria.dart';
import '../bloc/historial_paqueteria_bloc.dart';

/// Abre o descarga un PDF. En web, `sharePdf` lo descarga.
typedef AbrirPdf = Future<void> Function(List<int> bytes, String nombre);

Future<void> _abrirPdfPorDefecto(List<int> bytes, String nombre) async {
  await Printing.sharePdf(bytes: Uint8List.fromList(bytes), filename: nombre);
}

/// Subcategoría "Historial" de Paquetería: PDF diarios y mensuales guardados
/// cada noche, recuperación de días o meses pasados y vista previa de hoy.
class HistorialPaqueteriaView extends StatefulWidget {
  const HistorialPaqueteriaView({super.key, this.abrirPdf});

  /// Inyectable para pruebas; por defecto usa `Printing.sharePdf`.
  final AbrirPdf? abrirPdf;

  @override
  State<HistorialPaqueteriaView> createState() =>
      _HistorialPaqueteriaViewState();
}

class _HistorialPaqueteriaViewState extends State<HistorialPaqueteriaView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HistorialPaqueteriaBloc>().add(const HistorialSolicitado());
    });
  }

  Future<void> _recuperar(TipoHistorialPaqueteria tipo) async {
    final clave = tipo == TipoHistorialPaqueteria.diario
        ? await _elegirDia()
        : await _elegirMes();
    if (clave == null || !mounted) return;

    context.read<HistorialPaqueteriaBloc>().add(
      HistorialRecuperado(tipo, clave),
    );
  }

  Future<String?> _elegirDia() async {
    final ayer = DateTime.now().subtract(const Duration(days: 1));
    final elegido = await showDatePicker(
      context: context,
      initialDate: ayer,
      firstDate: DateTime(2025),
      lastDate: ayer,
      helpText: 'Día a recuperar',
    );
    if (elegido == null) return null;
    return '${elegido.year}-${_dos(elegido.month)}-${_dos(elegido.day)}';
  }

  Future<String?> _elegirMes() {
    final hoy = DateTime.now();
    final meses = List.generate(
      24,
      (i) => DateTime(hoy.year, hoy.month - 1 - i),
    ).where((mes) => mes.year >= 2025).toList();

    return showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Mes a recuperar'),
        children: [
          SizedBox(
            width: 320,
            height: 360,
            child: ListView(
              children: meses
                  .map(
                    (mes) => ListTile(
                      title: Text(
                        '${_nombresMeses[mes.month - 1]} ${mes.year}',
                      ),
                      onTap: () =>
                          Navigator.of(context)
                              .pop('${mes.year}-${_dos(mes.month)}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<HistorialPaqueteriaBloc, HistorialPaqueteriaState>(
      listenWhen: (previo, actual) =>
          previo.pdf != actual.pdf || previo.mensaje != actual.mensaje,
      listener: (context, state) {
        final bloc = context.read<HistorialPaqueteriaBloc>();
        final pdf = state.pdf;
        if (pdf != null) {
          (widget.abrirPdf ?? _abrirPdfPorDefecto)(
            pdf,
            state.nombrePdf ?? 'historial_paqueteria.pdf',
          );
          bloc.add(const PdfHistorialConsumido());
        }
        final mensaje = state.mensaje;
        if (mensaje != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(mensaje)));
          bloc.add(const MensajeHistorialConsumido());
        }
      },
      builder: (context, state) {
        final bloc = context.read<HistorialPaqueteriaBloc>();
        final esDiario = state.tipo == TipoHistorialPaqueteria.diario;

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Historial de paquetería',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Cada noche se guarda el PDF con los ingresos y retiros del día '
              'anterior, y el día 1 el del mes anterior completo.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.palette.inkMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: state.procesando
                      ? null
                      : () => bloc.add(const VistaPreviaHistorialSolicitada()),
                  icon: const Icon(Icons.preview_outlined),
                  label: const Text('Vista previa de hoy'),
                ),
                OutlinedButton.icon(
                  onPressed: state.procesando
                      ? null
                      : () => _recuperar(state.tipo),
                  icon: const Icon(Icons.history_rounded),
                  label: Text(
                    esDiario ? 'Recuperar un día' : 'Recuperar un mes',
                  ),
                ),
              ],
            ),
            if (state.procesando) ...[
              const SizedBox(height: AppSpacing.md),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'PDF guardados',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SegmentedButton<TipoHistorialPaqueteria>(
                  segments: const [
                    ButtonSegment(
                      value: TipoHistorialPaqueteria.diario,
                      label: Text('Diarios'),
                    ),
                    ButtonSegment(
                      value: TipoHistorialPaqueteria.mensual,
                      label: Text('Mensuales'),
                    ),
                  ],
                  selected: {state.tipo},
                  showSelectedIcon: false,
                  onSelectionChanged: (seleccion) =>
                      bloc.add(TipoHistorialCambiado(seleccion.first)),
                ),
                IconButton(
                  tooltip: 'Actualizar',
                  onPressed: state.cargando
                      ? null
                      : () => bloc.add(const HistorialSolicitado()),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.cargando && state.reportes.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (state.reportes.isEmpty)
              AppEmptyState(
                icon: Icons.folder_open_outlined,
                title: esDiario ? 'Sin PDF diarios' : 'Sin PDF mensuales',
                message: esDiario
                    ? 'El PDF diario se guarda solo a las 00:30 con los '
                          'movimientos del día anterior.'
                    : 'El PDF mensual se guarda solo el día 1 a las 00:30 con '
                          'los movimientos del mes anterior.',
              )
            else
              ...state.reportes.map(
                (reporte) => _TarjetaHistorial(
                  reporte: reporte,
                  habilitado: !state.procesando,
                  onDescargar: () => bloc.add(HistorialDescargado(reporte)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TarjetaHistorial extends StatelessWidget {
  const _TarjetaHistorial({
    required this.reporte,
    required this.habilitado,
    required this.onDescargar,
  });

  final HistorialPaqueteriaGuardado reporte;
  final bool habilitado;
  final VoidCallback onDescargar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.success.withValues(alpha: 0.12),
                borderRadius: AppRadii.mdAll,
              ),
              child: Icon(Icons.picture_as_pdf_outlined, color: p.success),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    etiquetaHistorialPaqueteria(reporte),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _detalle(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Descargar PDF',
              onPressed: habilitado ? onDescargar : null,
              icon: const Icon(Icons.download_rounded),
            ),
          ],
        ),
      ),
    );
  }

  String _detalle() {
    final partes = <String>[];
    final tamano = reporte.tamano;
    if (tamano != null) {
      partes.add('${(tamano / 1024).toStringAsFixed(1)} KB');
    }
    final generado = reporte.generadoEn?.toLocal();
    if (generado != null) {
      partes.add(
        'Generado ${_dos(generado.day)}/${_dos(generado.month)}/${generado.year} '
        '${_dos(generado.hour)}:${_dos(generado.minute)}',
      );
    }
    return partes.isEmpty ? 'PDF guardado' : partes.join(' · ');
  }
}

String _dos(int valor) => valor.toString().padLeft(2, '0');

const _nombresMeses = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// "Enero 2027" para un mensual; "26/01/2027" para un diario.
String etiquetaHistorialPaqueteria(HistorialPaqueteriaGuardado reporte) {
  final partes = reporte.clave.split('-');
  if (reporte.tipo == TipoHistorialPaqueteria.mensual && partes.length == 2) {
    final mes = int.tryParse(partes[1]) ?? 0;
    if (mes >= 1 && mes <= 12) return '${_nombresMeses[mes - 1]} ${partes[0]}';
  }
  if (partes.length == 3) return '${partes[2]}/${partes[1]}/${partes[0]}';
  return reporte.clave;
}
