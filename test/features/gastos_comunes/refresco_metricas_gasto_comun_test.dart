import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/metricas_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/entities/periodo_gasto_comun.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/repositories/gastos_comunes_repository.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/generar_boletas_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/guardar_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/listar_historial_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_configuracion_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_metricas_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/domain/usecases/obtener_periodo_gasto_comun_usecase.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/configuracion_gasto_comun_bloc.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/bloc/metricas_gasto_comun_bloc.dart';

const _ultimoPeriodo = '2026-12';

MetricasGastoComun _metricas(String periodo) => MetricasGastoComun(
  periodoSeleccionado: periodo,
  periodoNombre: periodo,
  totalUnidades: 10,
  unidadesPagadas: 5,
  porcentajePagado: 50,
  montoRecaudado: 100,
  montoEmitido: 200,
  montoGastosOrdinarios: 150,
  periodos: const [],
  recaudacion: const [],
);

PeriodoGastoComun _periodo(String estado) => PeriodoGastoComun(
  id: '1',
  periodo: _ultimoPeriodo,
  periodoNombre: 'Diciembre 2026',
  totalGastosOrdinarios: 0,
  totalGastosExtraordinarios: 0,
  tasaFondoReserva: 0,
  tasaInteresMora: 0,
  tarifaM3AguaCaliente: 0,
  estado: estado,
  generadoEn: null,
  generadoPor: null,
  boletasGeneradas: 0,
  existe: true,
);

class _FakeRepository implements GastosComunesRepository {
  _FakeRepository({this.falloGeneracion = false});

  final bool falloGeneracion;
  final pedidos = <String?>[];

  @override
  Future<Either<Failure, MetricasGastoComun>> obtenerMetricas({
    String? periodo,
  }) async {
    pedidos.add(periodo);
    return Right(_metricas(periodo ?? _ultimoPeriodo));
  }

  @override
  Future<Either<Failure, PeriodoGastoComun>> generarPeriodo(
    String periodo,
  ) async {
    if (falloGeneracion) return const Left(ServerFailure('Error'));
    return Right(_periodo('generado'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ConfiguracionGastoComunBloc _configuracionBloc(_FakeRepository repo) =>
    ConfiguracionGastoComunBloc(
      obtenerConfiguracion: ObtenerConfiguracionGastoComunUseCase(repo),
      guardarConfiguracion: GuardarConfiguracionGastoComunUseCase(repo),
      obtenerPeriodo: ObtenerPeriodoGastoComunUseCase(repo),
      guardarPeriodo: GuardarPeriodoGastoComunUseCase(repo),
      generarBoletas: GenerarBoletasGastoComunUseCase(repo),
      listarHistorial: ListarHistorialGastoComunUseCase(repo),
    );

void main() {
  group('MetricasGastoComunBloc', () {
    test(
      'sin selección manual, la recarga pide el periodo más reciente',
      () async {
        final repo = _FakeRepository();
        final bloc = MetricasGastoComunBloc(
          obtenerMetricas: ObtenerMetricasGastoComunUseCase(repo),
        );

        bloc.add(const MetricasSolicitadas());
        await pumpEventQueue();
        bloc.add(const MetricasSolicitadas());
        await pumpEventQueue();

        expect(repo.pedidos, [null, null]);
        await bloc.close();
      },
    );

    test('con selección manual, la recarga conserva ese periodo', () async {
      final repo = _FakeRepository();
      final bloc = MetricasGastoComunBloc(
        obtenerMetricas: ObtenerMetricasGastoComunUseCase(repo),
      );

      bloc.add(const PeriodoMetricaCambiado('2026-10'));
      await pumpEventQueue();
      bloc.add(const MetricasSolicitadas());
      await pumpEventQueue();

      expect(repo.pedidos, ['2026-10', '2026-10']);
      expect(bloc.state.periodoFijado, '2026-10');
      await bloc.close();
    });

    test('un periodo generado libera la selección manual', () async {
      final repo = _FakeRepository();
      final bloc = MetricasGastoComunBloc(
        obtenerMetricas: ObtenerMetricasGastoComunUseCase(repo),
      );

      bloc.add(const PeriodoMetricaCambiado('2026-10'));
      await pumpEventQueue();
      bloc.add(const PeriodoMetricaGenerado(_ultimoPeriodo));
      await pumpEventQueue();
      bloc.add(const MetricasSolicitadas());
      await pumpEventQueue();

      expect(repo.pedidos, ['2026-10', _ultimoPeriodo, null]);
      expect(bloc.state.periodoFijado, isNull);
      expect(bloc.state.metricas?.periodoSeleccionado, _ultimoPeriodo);
      await bloc.close();
    });
  });

  group('ConfiguracionGastoComunBloc', () {
    test('una generación exitosa incrementa el contador', () async {
      final bloc = _configuracionBloc(_FakeRepository());

      bloc.add(const GeneracionSolicitada(_ultimoPeriodo));
      await pumpEventQueue();

      expect(bloc.state.generacionesExitosas, 1);
      expect(bloc.state.periodo?.periodo, _ultimoPeriodo);
      await bloc.close();
    });

    test('una generación fallida no incrementa el contador', () async {
      final bloc = _configuracionBloc(_FakeRepository(falloGeneracion: true));

      bloc.add(const GeneracionSolicitada(_ultimoPeriodo));
      await pumpEventQueue();

      expect(bloc.state.generacionesExitosas, 0);
      await bloc.close();
    });
  });
}
