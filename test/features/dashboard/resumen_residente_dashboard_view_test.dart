import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_resumen_dashboard_residente_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/resumen_residente_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/resumen_residente_dashboard_view.dart';

class _FakeRepository implements MetricasDashboardRepository {
  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    return Right(
      ResumenDashboardResidente(
        deudas: const DeudaResidenteDashboard(
          totalPendiente: 45000,
          tieneDeuda: true,
        ),
        proximoGastoComun: ProximoGastoComunDashboard(
          periodo: '2026-12',
          periodoNombre: 'Diciembre 2026',
          fechaGeneracion: DateTime(2026, 12, 5),
          monto: 45000,
        ),
        noticias: const [
          NoticiaResumenDashboard(
            id: '1',
            titulo: 'Corte de agua programado',
            creadoEn: null,
          ),
        ],
        votaciones: [
          VotacionResumenDashboard(
            id: 'v1',
            titulo: 'Pintura de fachada',
            fechaFin: DateTime(2026, 12, 10),
            estadoVisual: EstadoVisualVotacion.porCaducar,
            diasRestantes: 2,
          ),
          VotacionResumenDashboard(
            id: 'v2',
            titulo: 'Cambio de reglamento',
            fechaFin: DateTime(2026, 12, 15),
            estadoVisual: EstadoVisualVotacion.vigente,
            diasRestantes: 7,
          ),
          VotacionResumenDashboard(
            id: 'v3',
            titulo: 'Votación cerrada',
            fechaFin: DateTime(2026, 12, 1),
            estadoVisual: EstadoVisualVotacion.finalizada,
            diasRestantes: 0,
          ),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('residente ve deuda, próximo gasto, noticias y votaciones', (
    tester,
  ) async {
    final bloc = ResumenResidenteBloc(
      obtenerResumen: ObtenerResumenDashboardResidenteUseCase(
        _FakeRepository(),
      ),
    );
    addTearDown(bloc.close);
    bloc.add(const ResumenResidenteSolicitado());

    await tester.pumpWidget(
      BlocProvider<ResumenResidenteBloc>.value(
        value: bloc,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ResumenResidenteDashboardView()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('RESUMEN DE TU COMUNIDAD'), findsOneWidget);
    expect(find.text('GASTOS COMUNES'), findsOneWidget);
    expect(find.text('Deuda pendiente'), findsOneWidget);
    expect(find.text('\$45.000'), findsOneWidget);
    expect(find.text('Diciembre 2026'), findsOneWidget);
    expect(find.text('ÚLTIMAS NOTICIAS'), findsOneWidget);
    expect(find.text('Corte de agua programado'), findsOneWidget);
    expect(find.text('VOTACIONES'), findsOneWidget);
    expect(find.text('Pintura de fachada'), findsOneWidget);
    expect(find.textContaining('Por caducar'), findsOneWidget);
    expect(find.textContaining('Vigente'), findsOneWidget);
    expect(find.textContaining('Finalizada'), findsOneWidget);
  });
}
