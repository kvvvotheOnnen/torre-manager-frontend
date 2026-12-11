import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/reservas/data/models/historial_quincho_dto.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/historial_quincho.dart';
import 'package:torre_manager_frontend/features/reservas/domain/repositories/historial_quincho_repository.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/descargar_historial_quincho_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/listar_historial_quincho_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/recuperar_historial_quincho_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/domain/usecases/vista_previa_historial_quincho_usecase.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/bloc/historial_quincho_bloc.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/historial_quincho_view.dart';

const _pdf = [0x25, 0x50, 0x44, 0x46];

const _diario = HistorialQuinchoGuardado(
  tipo: TipoHistorialQuincho.diario,
  clave: '2026-12-09',
  tamano: 2048,
);

const _mensual = HistorialQuinchoGuardado(
  tipo: TipoHistorialQuincho.mensual,
  clave: '2026-11',
);

class _FakeRepository implements HistorialQuinchoRepository {
  _FakeRepository({this.falloRecuperar = false});

  final bool falloRecuperar;
  final tiposListados = <TipoHistorialQuincho?>[];
  final descargados = <String>[];
  int vistasPrevias = 0;

  @override
  Future<Either<Failure, List<HistorialQuinchoGuardado>>> listar({
    TipoHistorialQuincho? tipo,
  }) async {
    tiposListados.add(tipo);
    return Right(tipo == TipoHistorialQuincho.mensual ? [_mensual] : [_diario]);
  }

  @override
  Future<Either<Failure, HistorialQuinchoGuardado>> recuperar(
    TipoHistorialQuincho tipo,
    String clave,
  ) async {
    if (falloRecuperar) {
      return const Left(ServerFailure('El período aún no termina.'));
    }
    return Right(HistorialQuinchoGuardado(tipo: tipo, clave: clave));
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialQuincho tipo,
    String clave,
  ) async {
    descargados.add('${tipo.name}/$clave');
    return const Right(_pdf);
  }

  @override
  Future<Either<Failure, List<int>>> vistaPrevia() async {
    vistasPrevias++;
    return const Right(_pdf);
  }
}

HistorialQuinchoBloc _bloc(_FakeRepository repo) => HistorialQuinchoBloc(
  listar: ListarHistorialQuinchoUseCase(repo),
  recuperar: RecuperarHistorialQuinchoUseCase(repo),
  descargar: DescargarHistorialQuinchoUseCase(repo),
  vistaPrevia: VistaPreviaHistorialQuinchoUseCase(repo),
);

Future<void> _asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('HistorialQuinchoDto', () {
    test('convierte el JSON en la entidad', () {
      final entidad = HistorialQuinchoDto.fromJson({
        'tipo': 'mensual',
        'clave': '2026-11',
        'tamano': '1024',
        'generado_en': '2026-12-01T03:30:00+00:00',
      }).toEntity();

      expect(entidad.tipo, TipoHistorialQuincho.mensual);
      expect(entidad.clave, '2026-11');
      expect(entidad.tamano, 1024);
      expect(entidad.generadoEn, isNotNull);
    });
  });

  group('HistorialQuinchoBloc', () {
    test('lista por tipo y recarga al cambiar el filtro', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);

      bloc.add(const HistorialSolicitado());
      await pumpEventQueue();
      expect(bloc.state.reportes, [_diario]);

      bloc.add(const TipoHistorialCambiado(TipoHistorialQuincho.mensual));
      await pumpEventQueue();

      expect(repo.tiposListados, [
        TipoHistorialQuincho.diario,
        TipoHistorialQuincho.mensual,
      ]);
      expect(bloc.state.reportes, [_mensual]);
      await bloc.close();
    });

    test('la vista previa entrega un PDF parcial', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);

      bloc.add(const VistaPreviaHistorialSolicitada());
      await pumpEventQueue();

      expect(repo.vistasPrevias, 1);
      expect(bloc.state.pdf, _pdf);
      expect(bloc.state.nombrePdf, startsWith('historial_quincho_parcial_'));

      bloc.add(const PdfHistorialConsumido());
      await pumpEventQueue();
      expect(bloc.state.pdf, isNull);
      await bloc.close();
    });

    test('recuperar agrega el reporte a la lista y lo descarga', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);
      bloc.add(const HistorialSolicitado());
      await pumpEventQueue();

      bloc.add(
        const HistorialRecuperado(TipoHistorialQuincho.diario, '2026-12-01'),
      );
      await pumpEventQueue();

      expect(bloc.state.reportes.map((r) => r.clave), [
        '2026-12-09',
        '2026-12-01',
      ]);
      expect(repo.descargados, ['diario/2026-12-01']);
      expect(bloc.state.nombrePdf, 'historial_quincho_diario_2026-12-01.pdf');
      expect(bloc.state.procesando, isFalse);
      await bloc.close();
    });

    test('un error al recuperar deja el mensaje y no descarga', () async {
      final repo = _FakeRepository(falloRecuperar: true);
      final bloc = _bloc(repo);

      bloc.add(
        const HistorialRecuperado(TipoHistorialQuincho.mensual, '2026-12'),
      );
      await pumpEventQueue();

      expect(bloc.state.mensaje, 'El período aún no termina.');
      expect(repo.descargados, isEmpty);
      expect(bloc.state.pdf, isNull);
      await bloc.close();
    });
  });

  group('HistorialQuinchoView', () {
    testWidgets('muestra los guardados y abre el PDF de la vista previa', (
      tester,
    ) async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);
      final abiertos = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            // Igual que en ReservasScreen: la sección vive dentro de una
            // lista con scroll (AppScrollView).
            body: BlocProvider.value(
              value: bloc,
              child: ListView(
                children: [
                  HistorialQuinchoView(
                    abrirPdf: (bytes, nombre) async => abiertos.add(nombre),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await _asentar(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Vista previa de hoy'), findsOneWidget);
      expect(find.text('09/12/2026'), findsOneWidget);
      expect(find.text('Recuperar un día'), findsOneWidget);

      await tester.tap(find.text('Vista previa de hoy'));
      await _asentar(tester);
      expect(abiertos.single, startsWith('historial_quincho_parcial_'));

      await tester.tap(find.byTooltip('Descargar PDF'));
      await _asentar(tester);
      expect(abiertos.last, 'historial_quincho_diario_2026-12-09.pdf');

      await tester.tap(find.text('Mensuales'));
      await _asentar(tester);
      expect(find.text('Noviembre 2026'), findsOneWidget);
      expect(find.text('Recuperar un mes'), findsOneWidget);
    });
  });
}
