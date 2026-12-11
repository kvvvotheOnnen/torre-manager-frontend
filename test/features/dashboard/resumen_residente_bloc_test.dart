import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_resumen_dashboard_residente_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/resumen_residente_bloc.dart';

ResumenDashboardResidente _resumen(int deuda) => ResumenDashboardResidente(
  deudas: DeudaResidenteDashboard(totalPendiente: deuda, tieneDeuda: deuda > 0),
  proximoGastoComun: null,
  noticias: const [],
  votaciones: const [],
);

class _FakeRepository implements MetricasDashboardRepository {
  _FakeRepository(this.respuestas);

  final List<Either<Failure, ResumenDashboardResidente>> respuestas;
  int llamadas = 0;

  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async => const Left(ServerFailure());

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async => respuestas[llamadas++];
}

ResumenResidenteBloc _crear(_FakeRepository repository) => ResumenResidenteBloc(
  obtenerResumen: ObtenerResumenDashboardResidenteUseCase(repository),
);

void main() {
  test('con resumen cargado, solicitarlo recarga en segundo plano', () async {
    final repository = _FakeRepository([
      Right(_resumen(1000)),
      Right(_resumen(0)),
    ]);
    final bloc = _crear(repository);
    addTearDown(bloc.close);

    bloc.add(const ResumenResidenteSolicitado());
    await bloc.stream.firstWhere(
      (s) => s.status == ResumenResidenteStatus.cargado,
    );

    final estados = <ResumenResidenteState>[];
    final sub = bloc.stream.listen(estados.add);
    bloc.add(const ResumenResidenteSolicitado());
    await bloc.stream.firstWhere((s) => s.resumen?.deudas?.totalPendiente == 0);
    await sub.cancel();

    expect(repository.llamadas, 2);
    expect(
      estados.any((s) => s.status == ResumenResidenteStatus.cargando),
      isFalse,
    );
  });

  test('si la recarga en segundo plano falla, conserva el resumen', () async {
    final repository = _FakeRepository([
      Right(_resumen(1000)),
      const Left(ServerFailure('caído')),
    ]);
    final bloc = _crear(repository);
    addTearDown(bloc.close);

    bloc.add(const ResumenResidenteSolicitado());
    await bloc.stream.firstWhere(
      (s) => s.status == ResumenResidenteStatus.cargado,
    );

    bloc.add(const ResumenResidenteSolicitado());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(repository.llamadas, 2);
    expect(bloc.state.status, ResumenResidenteStatus.cargado);
    expect(bloc.state.resumen?.deudas?.totalPendiente, 1000);
  });
}
