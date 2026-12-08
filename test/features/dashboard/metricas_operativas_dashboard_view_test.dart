import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_metricas_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/metricas_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/metricas_operativas_dashboard_view.dart';

class _FakeRepository implements MetricasDashboardRepository {
  @override
  Future<Either<Failure, MetricasOperativasDashboard>>
  obtenerOperativas() async {
    return const Right(
      MetricasOperativasDashboard(
        unidades: MetricasUnidadesDashboard(
          total: 10,
          conResidentes: 8,
          sinResidentes: 2,
        ),
        reservasPendientes: 3,
        paquetesPendientes: 4,
        publicacionesPendientes: 2,
      ),
    );
  }

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }
}

void main() {
  testWidgets('conserje solo ve sus secciones disponibles', (tester) async {
    final bloc = MetricasDashboardBloc(
      obtenerMetricas: ObtenerMetricasDashboardUseCase(_FakeRepository()),
    );
    addTearDown(bloc.close);
    bloc.add(const MetricasDashboardSolicitadas());

    await tester.pumpWidget(
      BlocProvider<MetricasDashboardBloc>.value(
        value: bloc,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MetricasOperativasDashboardView(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('RESUMEN OPERATIVO'), findsOneWidget);
    expect(find.text('GASTOS COMUNES'), findsNothing);
    expect(find.text('VOTACIONES'), findsNothing);
    expect(find.text('UNIDADES Y RESIDENTES'), findsOneWidget);
    expect(find.text('PENDIENTES DE OPERACIÓN'), findsOneWidget);
    expect(find.text('Reservas por aprobar'), findsOneWidget);
    expect(find.text('Paquetes sin retirar'), findsOneWidget);
    expect(find.text('Marketplace por aprobar'), findsOneWidget);
  });
}
