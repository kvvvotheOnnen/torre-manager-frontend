import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/unidad_reporte.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/reporte_diario.dart';
import 'package:torre_manager_frontend/features/reportes/domain/repositories/reportes_repository.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/descargar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/descargar_reporte_pagos_guardado_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/exportar_pagos_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_reportes_pagos_guardados_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/reporte_pagos_guardado.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/generar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_reportes_diarios_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/previsualizar_reporte_diario_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/bloc/reportes_diarios_bloc.dart';

class _FakeReportesRepository implements ReportesRepository {
  _FakeReportesRepository({this.reporte});

  final ReporteDiario? reporte;
  bool? ultimoForzar;

  @override
  Future<Either<Failure, List<ReporteDiario>>> listar({String? fecha}) async {
    return Right([?reporte]);
  }

  @override
  Future<Either<Failure, ReporteDiario>> generar(
    String fecha, {
    bool forzar = false,
  }) async {
    ultimoForzar = forzar;
    return reporte == null
        ? const Left(ServerFailure('Sin reporte.'))
        : Right(reporte!);
  }

  @override
  Future<Either<Failure, List<int>>> descargar(String fecha) async {
    return const Right([1, 2, 3]);
  }

  @override
  Future<Either<Failure, List<int>>> previsualizar(String fecha) async {
    return const Right([9, 8, 7]);
  }

  String? ultimoPeriodo;
  bool fallaExportar = false;

  @override
  Future<Either<Failure, List<int>>> exportarPagosGastoComun(
    String periodo,
  ) async {
    ultimoPeriodo = periodo;
    return fallaExportar
        ? const Left(ServerFailure('No se pudo generar el reporte.'))
        : const Right([5, 5, 5]);
  }

  String? ultimaDescargaGuardada;

  @override
  Future<Either<Failure, List<ReportePagosGuardado>>>
  listarPagosGuardados() async {
    return const Right([
      ReportePagosGuardado(tipo: TipoReportePagos.mensual, clave: '2027-01'),
      ReportePagosGuardado(tipo: TipoReportePagos.diario, clave: '2027-01-26'),
    ]);
  }

  @override
  Future<Either<Failure, List<int>>> descargarPagoGuardado(
    String tipo,
    String clave,
  ) async {
    ultimaDescargaGuardada = '$tipo/$clave';
    return const Right([4, 4]);
  }

  @override
  Future<Either<Failure, List<UnidadReporte>>>
  listarUnidadesGastoComun() async => const Right([]);

  @override
  Future<Either<Failure, List<int>>> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  }) async => const Right([1]);
}

void main() {
  const reporte = ReporteDiario(
    id: '1',
    proyectoId: '6',
    fecha: '2026-12-10',
    estado: 'generado',
  );

  test('carga el reporte de la fecha solicitada', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(ReportesSolicitados(fecha: DateTime(2026, 12, 10)));
    await pumpEventQueue();

    expect(bloc.state.reportes, const [reporte]);
    expect(bloc.state.fecha, DateTime(2026, 12, 10));
    expect(bloc.state.cargando, isFalse);

    await bloc.close();
  });

  test('descarga el PDF del reporte seleccionado', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(ReportesSolicitados(fecha: DateTime(2026, 12, 10)));
    await pumpEventQueue();
    bloc.add(const ReporteDescargado());
    await pumpEventQueue();

    expect(bloc.state.pdfDescargado, isNotNull);
    expect(bloc.state.nombrePdf, 'reporte_diario_2026-12-10.pdf');

    await bloc.close();
  });

  test('envía forzar al regenerar el reporte', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(ReportesSolicitados(fecha: DateTime(2026, 12, 10)));
    await pumpEventQueue();
    bloc.add(const ReporteGenerado(forzar: true));
    await pumpEventQueue();

    expect(repository.ultimoForzar, isTrue);

    await bloc.close();
  });

  test('genera la vista previa parcial sin tocar la lista', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(ReportesSolicitados(fecha: DateTime(2026, 12, 10)));
    await pumpEventQueue();
    bloc.add(const VistaPreviaSolicitada());
    await pumpEventQueue();

    expect(bloc.state.pdfDescargado, isNotNull);
    expect(bloc.state.nombrePdf, 'reporte_parcial_2026-12-10.pdf');
    expect(bloc.state.reportes, const [reporte]);

    await bloc.close();
  });

  test('exporta el PDF de pagos de gasto común del mes elegido', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(PagosGastoComunExportados(DateTime(2027, 1)));
    await pumpEventQueue();

    expect(repository.ultimoPeriodo, '2027-01');
    expect(bloc.state.exportandoPagos, isFalse);
    expect(bloc.state.pdfDescargado, isNotNull);
    expect(bloc.state.nombrePdf, 'pagos-gastos-comunes-2027-01.pdf');

    await bloc.close();
  });

  test('muestra el error si falla la exportación de pagos', () async {
    final repository = _FakeReportesRepository(reporte: reporte)
      ..fallaExportar = true;
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(PagosGastoComunExportados(DateTime(2027, 1)));
    await pumpEventQueue();

    expect(bloc.state.exportandoPagos, isFalse);
    expect(bloc.state.pdfDescargado, isNull);
    expect(bloc.state.mensaje, 'No se pudo generar el reporte.');

    await bloc.close();
  });

  test('lista y descarga los reportes de pagos guardados', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(const PagosGuardadosSolicitados());
    await pumpEventQueue();

    expect(bloc.state.guardadosCargados, isTrue);
    expect(bloc.state.pagosGuardados, hasLength(2));

    bloc.add(PagoGuardadoDescargado(bloc.state.pagosGuardados.first));
    await pumpEventQueue();

    expect(repository.ultimaDescargaGuardada, 'mensual/2027-01');
    expect(bloc.state.descargandoGuardado, isNull);
    expect(bloc.state.nombrePdf, 'pagos-gastos-comunes-mensual-2027-01.pdf');

    await bloc.close();
  });

  test('la vista previa del mes en curso se nombra como parcial', () async {
    final repository = _FakeReportesRepository(reporte: reporte);
    final bloc = ReportesDiariosBloc(
      listar: ListarReportesDiariosUseCase(repository),
      generar: GenerarReporteDiarioUseCase(repository),
      descargar: DescargarReporteDiarioUseCase(repository),
      previsualizar: PrevisualizarReporteDiarioUseCase(repository),
      exportarPagos: ExportarPagosGastoComunUseCase(repository),
      listarGuardados: ListarReportesPagosGuardadosUseCase(repository),
      descargarGuardado: DescargarReportePagosGuardadoUseCase(repository),
    );

    bloc.add(PagosGastoComunExportados(DateTime(2027, 1), parcial: true));
    await pumpEventQueue();

    expect(bloc.state.nombrePdf, 'pagos-gastos-comunes-2027-01-parcial.pdf');

    await bloc.close();
  });
}
