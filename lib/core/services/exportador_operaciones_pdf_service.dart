import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/control_acceso/domain/entities/visita.dart';
import '../../features/marketplace/domain/entities/publicacion_marketplace.dart';
import '../../features/paqueteria/domain/entities/paquete.dart';
import '../utils/formato_moneda.dart';

class ExportadorOperacionesPdfService {
  const ExportadorOperacionesPdfService._();

  static Future<void> exportarPaquetesRetirados({
    required List<Paquete> paquetes,
    String? filtroBusqueda,
    String? proyectoNombre,
  }) async {
    final ahora = DateTime.now();
    final bytes = await generarBytesPaquetesRetirados(
      paquetes: paquetes,
      filtroBusqueda: filtroBusqueda,
      proyectoNombre: proyectoNombre,
      fechaGeneracion: ahora,
    );
    final marca = _marcaTiempoArchivo(ahora);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'paquetes_retirados_$marca.pdf',
    );
  }

  static Future<void> exportarVisitasPasadas({
    required List<Visita> visitas,
    String? filtroBusqueda,
    String? filtroEstado,
    String? proyectoNombre,
  }) async {
    final ahora = DateTime.now();
    final bytes = await generarBytesVisitasPasadas(
      visitas: visitas,
      filtroBusqueda: filtroBusqueda,
      filtroEstado: filtroEstado,
      proyectoNombre: proyectoNombre,
      fechaGeneracion: ahora,
    );
    final marca = _marcaTiempoArchivo(ahora);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'visitas_pasadas_$marca.pdf',
    );
  }

  static Future<Uint8List> generarBytesPaquetesRetirados({
    required List<Paquete> paquetes,
    String? filtroBusqueda,
    String? proyectoNombre,
    DateTime? fechaGeneracion,
  }) async {
    final ahora = fechaGeneracion ?? DateTime.now();
    final doc = pw.Document(
      title: 'Reporte de Paquetes Retirados',
      author: 'Torre Manager',
    );

    final filtroTexto =
        (filtroBusqueda != null && filtroBusqueda.trim().isNotEmpty)
        ? 'Búsqueda: "${filtroBusqueda.trim()}"'
        : 'Todos los paquetes retirados';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _construirEncabezado(
          titulo: 'REPORTE DE PAQUETES RETIRADOS',
          subtitulo: '${proyectoNombre ?? 'Condominio'} · Módulo de Paquetería',
          fechaGeneracion: _formatearFechaHora(ahora),
          filtroAplicado: filtroTexto,
          totalRegistros: '${paquetes.length} paquetes retirados',
        ),
        footer: (context) => _construirPiePagina(context),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Paquete',
              'Remitente',
              'Unidad · Destinatario',
              'Recepción',
              'Fecha retiro',
              'Retirado por',
            ],
            data: paquetes.map((p) {
              final unidad = p.unidadIdentificador ?? 'Sin unidad';
              final residente =
                  (p.residenteNombre != null && p.residenteNombre!.isNotEmpty)
                  ? ' · ${p.residenteNombre}'
                  : '';
              return [
                p.descripcion,
                p.remitente ?? '-',
                '$unidad$residente',
                _formatearFechaString(p.fechaRecepcion),
                _formatearFechaString(p.fechaRetiro),
                (p.retiradoPorNombre != null && p.retiradoPorNombre!.isNotEmpty)
                    ? p.retiradoPorNombre!
                    : '-',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey50,
            ),
            cellStyle: const pw.TextStyle(
              fontSize: 8.5,
              color: PdfColors.blueGrey800,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 6,
            ),
            border: pw.TableBorder.all(
              color: PdfColors.blueGrey100,
              width: 0.5,
            ),
            columnWidths: const {
              0: pw.FlexColumnWidth(2.2),
              1: pw.FlexColumnWidth(1.4),
              2: pw.FlexColumnWidth(2.0),
              3: pw.FlexColumnWidth(1.2),
              4: pw.FlexColumnWidth(1.2),
              5: pw.FlexColumnWidth(1.6),
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<Uint8List> generarBytesVisitasPasadas({
    required List<Visita> visitas,
    String? filtroBusqueda,
    String? filtroEstado,
    String? proyectoNombre,
    DateTime? fechaGeneracion,
  }) async {
    final ahora = fechaGeneracion ?? DateTime.now();
    final doc = pw.Document(
      title: 'Reporte de Visitas Pasadas',
      author: 'Torre Manager',
    );

    final partesFiltro = <String>[
      if (filtroEstado != null && filtroEstado.trim().isNotEmpty)
        'Estado: ${filtroEstado.trim()}'
      else
        'Todos los estados',
      if (filtroBusqueda != null && filtroBusqueda.trim().isNotEmpty)
        'Búsqueda: "${filtroBusqueda.trim()}"',
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _construirEncabezado(
          titulo: 'REPORTE DE VISITAS PASADAS',
          subtitulo:
              '${proyectoNombre ?? 'Condominio'} · Módulo de Control de Acceso',
          fechaGeneracion: _formatearFechaHora(ahora),
          filtroAplicado: partesFiltro.join(' · '),
          totalRegistros: '${visitas.length} visitas pasadas',
        ),
        footer: (context) => _construirPiePagina(context),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Visitante',
              'Documento',
              'Unidad · Residente',
              'Fecha y horario',
              'Estado',
              'Vehículo / Notas',
            ],
            data: visitas.map((v) {
              final residente =
                  (v.usuarioNombre != null && v.usuarioNombre!.isNotEmpty)
                  ? ' · ${v.usuarioNombre}'
                  : '';
              final personas = v.cantidadPersonas > 1
                  ? ' (${v.cantidadPersonas} pers.)'
                  : '';
              final extras = <String>[
                if (v.patente != null && v.patente!.isNotEmpty)
                  'Patente: ${v.patente}',
                if (v.notas != null && v.notas!.isNotEmpty) v.notas!,
              ];
              return [
                '${v.nombreVisitante}$personas',
                (v.documento != null && v.documento!.isNotEmpty)
                    ? v.documento!
                    : '-',
                '${v.unidadIdentificador}$residente',
                '${formatearFecha(v.fecha)} · ${v.rangoHorario}',
                v.estado.etiqueta,
                extras.isEmpty ? '-' : extras.join(' · '),
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey50,
            ),
            cellStyle: const pw.TextStyle(
              fontSize: 8.5,
              color: PdfColors.blueGrey800,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 6,
            ),
            border: pw.TableBorder.all(
              color: PdfColors.blueGrey100,
              width: 0.5,
            ),
            columnWidths: const {
              0: pw.FlexColumnWidth(2.0),
              1: pw.FlexColumnWidth(1.3),
              2: pw.FlexColumnWidth(2.0),
              3: pw.FlexColumnWidth(1.7),
              4: pw.FlexColumnWidth(1.1),
              5: pw.FlexColumnWidth(1.7),
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> exportarOperacionesMarketplace({
    required List<PublicacionMarketplace> publicaciones,
    String? filtroBusqueda,
    String? filtroCategoria,
    String? proyectoNombre,
  }) async {
    final ahora = DateTime.now();
    final bytes = await generarBytesOperacionesMarketplace(
      publicaciones: publicaciones,
      filtroBusqueda: filtroBusqueda,
      filtroCategoria: filtroCategoria,
      proyectoNombre: proyectoNombre,
      fechaGeneracion: ahora,
    );
    final marca = _marcaTiempoArchivo(ahora);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'operaciones_marketplace_$marca.pdf',
    );
  }

  static Future<Uint8List> generarBytesOperacionesMarketplace({
    required List<PublicacionMarketplace> publicaciones,
    String? filtroBusqueda,
    String? filtroCategoria,
    String? proyectoNombre,
    DateTime? fechaGeneracion,
  }) async {
    final ahora = fechaGeneracion ?? DateTime.now();
    final doc = pw.Document(
      title: 'Reporte de Operaciones de Marketplace',
      author: 'Torre Manager',
    );

    final partesFiltro = <String>[
      if (filtroCategoria != null && filtroCategoria.trim().isNotEmpty)
        'Categoría: ${filtroCategoria.trim()}'
      else
        'Todas las categorías',
      if (filtroBusqueda != null && filtroBusqueda.trim().isNotEmpty)
        'Búsqueda: "${filtroBusqueda.trim()}"',
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _construirEncabezado(
          titulo: 'REPORTE DE OPERACIONES DE MARKETPLACE',
          subtitulo:
              '${proyectoNombre ?? 'Condominio'} · Módulo de Marketplace',
          fechaGeneracion: _formatearFechaHora(ahora),
          filtroAplicado: partesFiltro.join(' · '),
          totalRegistros: '${publicaciones.length} publicaciones',
        ),
        footer: (context) => _construirPiePagina(context),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Publicación',
              'Descripción',
              'Estado',
              'Fecha de operación',
              'Categoría',
              'Precio',
              'Motivo',
            ],
            data: publicaciones.map((p) {
              final fecha = p.fechaOperacion;
              return [
                p.titulo,
                p.descripcion.trim().isEmpty ? '-' : p.descripcion,
                p.estado.etiqueta,
                fecha == null ? '-' : formatearFecha(fecha),
                p.categoria.etiqueta,
                formatearPrecio(p.precio),
                (p.motivoEliminacion != null &&
                        p.motivoEliminacion!.trim().isNotEmpty)
                    ? p.motivoEliminacion!
                    : '-',
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey900,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey50,
            ),
            cellStyle: const pw.TextStyle(
              fontSize: 8.5,
              color: PdfColors.blueGrey800,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 6,
            ),
            border: pw.TableBorder.all(
              color: PdfColors.blueGrey100,
              width: 0.5,
            ),
            columnWidths: const {
              0: pw.FlexColumnWidth(2.0),
              1: pw.FlexColumnWidth(2.8),
              2: pw.FlexColumnWidth(0.9),
              3: pw.FlexColumnWidth(1.2),
              4: pw.FlexColumnWidth(1.2),
              5: pw.FlexColumnWidth(1.0),
              6: pw.FlexColumnWidth(1.9),
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _construirEncabezado({
    required String titulo,
    required String subtitulo,
    required String fechaGeneracion,
    required String filtroAplicado,
    required String totalRegistros,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  titulo,
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  subtitulo,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.blueGrey600,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Generado: $fechaGeneracion',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.blueGrey700,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Filtro: $filtroAplicado',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.blueGrey700,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Total: $totalRegistros',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(color: PdfColors.blueGrey200, thickness: 1),
      ],
    );
  }

  static pw.Widget _construirPiePagina(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: PdfColors.blueGrey100, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Torre Manager · Reporte de Operaciones',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColors.blueGrey500,
            ),
          ),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColors.blueGrey500,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatearFechaString(String? valor) {
    if (valor == null || valor.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(valor.trim());
    if (parsed == null) return valor;
    final fecha = formatearFecha(parsed);
    final hora = parsed.hour.toString().padLeft(2, '0');
    final min = parsed.minute.toString().padLeft(2, '0');
    if (parsed.hour == 0 && parsed.minute == 0) return fecha;
    return '$fecha $hora:$min';
  }

  static String _formatearFechaHora(DateTime dt) {
    final fecha = formatearFecha(dt);
    final hora = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$fecha $hora:$min';
  }

  static String _marcaTiempoArchivo(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y$m${d}_$h$min';
  }
}
