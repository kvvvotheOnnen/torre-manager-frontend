import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/paqueteria/data/models/historial_paqueteria_dto.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/entities/historial_paqueteria.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/repositories/historial_paqueteria_repository.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/usecases/descargar_historial_paqueteria_usecase.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/usecases/listar_historial_paqueteria_usecase.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/usecases/recuperar_historial_paqueteria_usecase.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/usecases/vista_previa_historial_paqueteria_usecase.dart';
import 'package:torre_manager_frontend/features/paqueteria/presentation/bloc/historial_paqueteria_bloc.dart';
import 'package:torre_manager_frontend/features/paqueteria/presentation/widgets/historial_paqueteria_view.dart';

const _pdf = [0x25, 0x50, 0x44, 0x46];

const _diario = HistorialPaqueteriaGuardado(
  tipo: TipoHistorialPaqueteria.diario,
  clave: '2026-12-09',
  tamano: 2048,
);

const _mensual = HistorialPaqueteriaGuardado(
  tipo: TipoHistorialPaqueteria.mensual,
  clave: '2026-11',
);

class _FakeRepository implements HistorialPaqueteriaRepository {
  _FakeRepository({this.falloRecuperar = false});

  final bool falloRecuperar;
  final tiposListados = <TipoHistorialPaqueteria?>[];
  final descargados = <String>[];
  int vistasPrevias = 0;

  @override
  Future<Either<Failure, List<HistorialPaqueteriaGuardado>>> listar({
    TipoHistorialPaqueteria? tipo,
  }) async {
    tiposListados.add(tipo);
    return Right(
      tipo == TipoHistorialPaqueteria.mensual ? [_mensual] : [_diario],
    );
  }

  @override
  Future<Either<Failure, HistorialPaqueteriaGuardado>> recuperar(
    TipoHistorialPaqueteria tipo,
    String clave,
  ) async {
    if (falloRecuperar) {
      return const Left(ServerFailure('El período aún no termina.'));
    }
    return Right(HistorialPaqueteriaGuardado(tipo: tipo, clave: clave));
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialPaqueteria tipo,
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

HistorialPaqueteriaBloc _bloc(_FakeRepository repo) => HistorialPaqueteriaBloc(
  listar: ListarHistorialPaqueteriaUseCase(repo),
  recuperar: RecuperarHistorialPaqueteriaUseCase(repo),
  descargar: DescargarHistorialPaqueteriaUseCase(repo),
  vistaPrevia: VistaPreviaHistorialPaqueteriaUseCase(repo),
);

Future<void> _asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('HistorialPaqueteriaDto', () {
    test('convierte el JSON en la entidad', () {
      final entidad = HistorialPaqueteriaDto.fromJson({
        'tipo': 'mensual',
        'clave': '2026-11',
        'tamano': '1024',
        'generado_en': '2026-12-01T03:30:00+00:00',
      }).toEntity();

      expect(entidad.tipo, TipoHistorialPaqueteria.mensual);
      expect(entidad.clave, '2026-11');
      expect(entidad.tamano, 1024);
      expect(entidad.generadoEn, isNotNull);
    });
  });

  group('HistorialPaqueteriaBloc', () {
    test('lista por tipo y recarga al cambiar el filtro', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);

      bloc.add(const HistorialSolicitado());
      await pumpEventQueue();
      expect(bloc.state.reportes, [_diario]);

      bloc.add(const TipoHistorialCambiado(TipoHistorialPaqueteria.mensual));
      await pumpEventQueue();

      expect(repo.tiposListados, [
        TipoHistorialPaqueteria.diario,
        TipoHistorialPaqueteria.mensual,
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
      expect(bloc.state.nombrePdf, startsWith('historial_paqueteria_parcial_'));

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
        const HistorialRecuperado(TipoHistorialPaqueteria.diario, '2026-12-01'),
      );
      await pumpEventQueue();

      expect(bloc.state.reportes.map((r) => r.clave), [
        '2026-12-09',
        '2026-12-01',
      ]);
      expect(repo.descargados, ['diario/2026-12-01']);
      expect(
        bloc.state.nombrePdf,
        'historial_paqueteria_diario_2026-12-01.pdf',
      );
      expect(bloc.state.procesando, isFalse);
      await bloc.close();
    });

    test('un error al recuperar deja el mensaje y no descarga', () async {
      final repo = _FakeRepository(falloRecuperar: true);
      final bloc = _bloc(repo);

      bloc.add(
        const HistorialRecuperado(TipoHistorialPaqueteria.mensual, '2026-12'),
      );
      await pumpEventQueue();

      expect(bloc.state.mensaje, 'El período aún no termina.');
      expect(repo.descargados, isEmpty);
      expect(bloc.state.pdf, isNull);
      await bloc.close();
    });
  });

  group('HistorialPaqueteriaView', () {
    testWidgets('muestra los guardados y abre el PDF de la vista previa', (
      tester,
    ) async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);
      final abiertos = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider.value(
              value: bloc,
              child: HistorialPaqueteriaView(
                abrirPdf: (bytes, nombre) async => abiertos.add(nombre),
              ),
            ),
          ),
        ),
      );
      await _asentar(tester);

      expect(find.text('09/12/2026'), findsOneWidget);
      expect(find.text('Recuperar un día'), findsOneWidget);

      await tester.tap(find.text('Vista previa de hoy'));
      await _asentar(tester);
      expect(abiertos.single, startsWith('historial_paqueteria_parcial_'));

      await tester.tap(find.byTooltip('Descargar PDF'));
      await _asentar(tester);
      expect(abiertos.last, 'historial_paqueteria_diario_2026-12-09.pdf');

      await tester.tap(find.text('Mensuales'));
      await _asentar(tester);
      expect(find.text('Noviembre 2026'), findsOneWidget);
      expect(find.text('Recuperar un mes'), findsOneWidget);
    });
  });
}
