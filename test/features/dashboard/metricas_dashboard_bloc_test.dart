import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_metricas_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_resumen_dashboard_residente_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/metricas_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/resumen_residente_bloc.dart';

class _FakeMetricasRepository implements MetricasDashboardRepository {
  _FakeMetricasRepository({this.operativas, this.resumen});

  final Either<Failure, MetricasOperativasDashboard>? operativas;
  final Either<Failure, ResumenDashboardResidente>? resumen;

  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async {
    return operativas ?? const Left(ServerFailure('Sin datos'));
  }

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    return resumen ?? const Left(ServerFailure('Sin datos'));
  }
}

const _metricas = MetricasOperativasDashboard(
  unidades: MetricasUnidadesDashboard(
    total: 10,
    conResidentes: 8,
    sinResidentes: 2,
  ),
  reservasPendientes: 3,
);

const _resumen = ResumenDashboardResidente(
  deudas: DeudaResidenteDashboard(totalPendiente: 0, tieneDeuda: false),
);

void main() {
  test('metricas emite cargando, cargado y limpia', () async {
    final bloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(
        _FakeMetricasRepository(operativas: const Right(_metricas)),
      ),
    );
    final estados = <MetricasDashboardState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const MetricasDashboardSolicitadas());
    await pumpEventQueue();

    expect(estados.first.status, MetricasDashboardStatus.cargando);
    expect(estados.last.status, MetricasDashboardStatus.cargado);
    expect(estados.last.metricas, _metricas);
    expect(estados.last.tieneDatos, isTrue);

    bloc.add(const MetricasDashboardLimpiadas());
    await pumpEventQueue();
    expect(estados.last.status, MetricasDashboardStatus.inicial);

    await suscripcion.cancel();
    await bloc.close();
  });

  test('metricas conserva el mensaje de error', () async {
    final bloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(
        _FakeMetricasRepository(
          operativas: const Left(ServerFailure('No permitido')),
        ),
      ),
    );
    final estados = <MetricasDashboardState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const MetricasDashboardRefrescadas());
    await pumpEventQueue();

    expect(estados.last.status, MetricasDashboardStatus.error);
    expect(estados.last.mensaje, 'No permitido');
    expect(estados.last.tieneError, isTrue);

    await suscripcion.cancel();
    await bloc.close();
  });

  test('solicitar con datos cargados recarga sin emitir cargando', () async {
    final repo = _SecuenciaMetricasRepository(const [
      Right(_metricas),
      Right(_metricasNuevas),
    ]);
    final bloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(repo),
    );

    bloc.add(const MetricasDashboardSolicitadas());
    await pumpEventQueue();

    final estados = <MetricasDashboardState>[];
    final suscripcion = bloc.stream.listen(estados.add);
    bloc.add(const MetricasDashboardSolicitadas());
    await pumpEventQueue();

    expect(repo.llamadas, 2);
    expect(
      estados.map((e) => e.status),
      isNot(contains(MetricasDashboardStatus.cargando)),
    );
    expect(bloc.state.metricas, _metricasNuevas);

    await suscripcion.cancel();
    await bloc.close();
  });

  test('recarga silenciosa fallida conserva las métricas', () async {
    final repo = _SecuenciaMetricasRepository(const [
      Right(_metricas),
      Left(ServerFailure('Sin conexión')),
    ]);
    final bloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(repo),
    );

    bloc.add(const MetricasDashboardSolicitadas());
    await pumpEventQueue();
    bloc.add(const MetricasDashboardSolicitadas());
    await pumpEventQueue();

    expect(repo.llamadas, 2);
    expect(bloc.state.status, MetricasDashboardStatus.cargado);
    expect(bloc.state.metricas, _metricas);

    await bloc.close();
  });

  test('resumen residente emite cargado y limpia', () async {
    final bloc = ResumenResidenteBloc(
      obtenerResumen: ObtenerResumenDashboardResidenteUseCase(
        _FakeMetricasRepository(resumen: const Right(_resumen)),
      ),
    );
    final estados = <ResumenResidenteState>[];
    final suscripcion = bloc.stream.listen(estados.add);

    bloc.add(const ResumenResidenteSolicitado());
    await pumpEventQueue();

    expect(estados.first.status, ResumenResidenteStatus.cargando);
    expect(estados.last.status, ResumenResidenteStatus.cargado);
    expect(estados.last.resumen, _resumen);

    bloc.add(const ResumenResidenteLimpiado());
    await pumpEventQueue();
    expect(estados.last.status, ResumenResidenteStatus.inicial);

    await suscripcion.cancel();
    await bloc.close();
  });
}

class _SecuenciaMetricasRepository implements MetricasDashboardRepository {
  _SecuenciaMetricasRepository(this.respuestas);

  final List<Either<Failure, MetricasOperativasDashboard>> respuestas;
  int llamadas = 0;

  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async => respuestas[llamadas++];

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async => const Left(ServerFailure('Sin datos'));
}

const _metricasNuevas = MetricasOperativasDashboard(
  unidades: MetricasUnidadesDashboard(
    total: 12,
    conResidentes: 9,
    sinResidentes: 3,
  ),
  reservasPendientes: 1,
);
