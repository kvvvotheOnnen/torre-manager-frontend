import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/widgets/charts/donut_chart.dart';
import 'package:torre_manager_frontend/core/widgets/charts/horizontal_bar_chart.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/metricas_operativas_dashboard.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/entities/resumen_dashboard_residente.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/repositories/metricas_dashboard_repository.dart';
import 'package:torre_manager_frontend/features/dashboard/domain/usecases/obtener_metricas_dashboard_usecase.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/bloc/metricas_dashboard_bloc.dart';
import 'package:torre_manager_frontend/features/dashboard/presentation/widgets/metricas_conserje_dashboard_view.dart';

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
        publicacionesDisponibles: 5,
        solicitudesResidentesPendientes: 6,
        controlAcceso: MetricasControlAccesoDashboard(
          visitasEsperadasHoy: 4,
          accesosAbiertos: 2,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, ResumenDashboardResidente>>
  obtenerResumenResidente() async {
    return const Left(ServerFailure('No disponible en la prueba.'));
  }
}

Widget _app(MetricasDashboardBloc bloc) {
  return BlocProvider<MetricasDashboardBloc>.value(
    value: bloc,
    child: const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(child: MetricasConserjeDashboardView()),
      ),
    ),
  );
}

MetricasDashboardBloc _bloc() {
  final bloc = MetricasDashboardBloc(
    obtenerMetricas: ObtenerMetricasDashboardUseCase(_FakeRepository()),
  );
  bloc.add(const MetricasDashboardSolicitadas());
  return bloc;
}

void main() {
  testWidgets('escritorio muestra unidades y pendientes como gráficos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(_app(bloc));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('RESUMEN OPERATIVO'), findsOneWidget);
    expect(find.text('GASTOS COMUNES'), findsNothing);
    expect(find.text('VOTACIONES'), findsNothing);
    expect(find.text('UNIDADES Y RESIDENTES'), findsOneWidget);
    expect(find.text('PENDIENTES DE GESTIÓN'), findsOneWidget);
    expect(find.text('CONTROL DE ACCESO'), findsOneWidget);
    expect(find.text('MARKETPLACE'), findsOneWidget);
    expect(find.byType(DonutChart), findsNWidgets(2));
    expect(find.byType(HorizontalBarChart), findsNWidgets(2));
    expect(find.text('Paquetes sin retirar'), findsOneWidget);
    expect(find.text('Reservas por aprobar'), findsOneWidget);
    expect(find.text('Solicitudes de vinculación'), findsOneWidget);
    expect(find.text('Visitas esperadas hoy'), findsOneWidget);
    expect(find.text('Accesos abiertos'), findsOneWidget);
    expect(find.text('Por aprobar'), findsOneWidget);
    expect(find.text('Disponibles'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('móvil apila las tarjetas sin overflow', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bloc = _bloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(_app(bloc));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(DonutChart), findsNWidgets(2));
    expect(find.byType(HorizontalBarChart), findsNWidgets(2));
    expect(find.text('Solicitudes de vinculación'), findsOneWidget);
    expect(find.text('Visitas esperadas hoy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
