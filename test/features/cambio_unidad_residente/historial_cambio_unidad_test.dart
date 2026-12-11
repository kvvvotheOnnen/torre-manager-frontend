import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/data/models/historial_cambio_unidad_dto.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/entities/historial_cambio_unidad.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/repositories/historial_cambio_unidad_repository.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/descargar_historial_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/listar_historial_pdf_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/recuperar_historial_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/domain/usecases/vista_previa_historial_cambio_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/presentation/bloc/historial_cambio_unidad_bloc.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/presentation/widgets/historial_cambio_unidad_view.dart';

const _pdf = [0x25, 0x50, 0x44, 0x46];

const _diario = HistorialCambioUnidadGuardado(
  tipo: TipoHistorialCambioUnidad.diario,
  clave: '2026-12-09',
  tamano: 2048,
);

const _mensual = HistorialCambioUnidadGuardado(
  tipo: TipoHistorialCambioUnidad.mensual,
  clave: '2026-11',
);

class _FakeRepository implements HistorialCambioUnidadRepository {
  _FakeRepository({this.falloRecuperar = false});

  final bool falloRecuperar;
  final tiposListados = <TipoHistorialCambioUnidad?>[];
  final descargados = <String>[];
  int vistasPrevias = 0;

  @override
  Future<Either<Failure, List<HistorialCambioUnidadGuardado>>> listar({
    TipoHistorialCambioUnidad? tipo,
  }) async {
    tiposListados.add(tipo);
    return Right(
      tipo == TipoHistorialCambioUnidad.mensual ? [_mensual] : [_diario],
    );
  }

  @override
  Future<Either<Failure, HistorialCambioUnidadGuardado>> recuperar(
    TipoHistorialCambioUnidad tipo,
    String clave,
  ) async {
    if (falloRecuperar) {
      return const Left(ServerFailure('El período aún no termina.'));
    }
    return Right(HistorialCambioUnidadGuardado(tipo: tipo, clave: clave));
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialCambioUnidad tipo,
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

HistorialCambioUnidadBloc _bloc(_FakeRepository repo) =>
    HistorialCambioUnidadBloc(
      listar: ListarHistorialPdfCambioUnidadUseCase(repo),
      recuperar: RecuperarHistorialCambioUnidadUseCase(repo),
      descargar: DescargarHistorialCambioUnidadUseCase(repo),
      vistaPrevia: VistaPreviaHistorialCambioUnidadUseCase(repo),
    );

Future<void> _asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('HistorialCambioUnidadDto', () {
    test('convierte el JSON en la entidad', () {
      final entidad = HistorialCambioUnidadDto.fromJson({
        'tipo': 'mensual',
        'clave': '2026-11',
        'tamano': '1024',
        'generado_en': '2026-12-01T03:30:00+00:00',
      }).toEntity();

      expect(entidad.tipo, TipoHistorialCambioUnidad.mensual);
      expect(entidad.clave, '2026-11');
      expect(entidad.tamano, 1024);
      expect(entidad.generadoEn, isNotNull);
    });
  });

  group('HistorialCambioUnidadBloc', () {
    test('lista por tipo y recarga al cambiar el filtro', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);

      bloc.add(const HistorialSolicitado());
      await pumpEventQueue();
      expect(bloc.state.reportes, [_diario]);

      bloc.add(const TipoHistorialCambiado(TipoHistorialCambioUnidad.mensual));
      await pumpEventQueue();

      expect(repo.tiposListados, [
        TipoHistorialCambioUnidad.diario,
        TipoHistorialCambioUnidad.mensual,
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
      expect(
        bloc.state.nombrePdf,
        startsWith('historial_cambio_unidad_parcial_'),
      );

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
        const HistorialRecuperado(
          TipoHistorialCambioUnidad.diario,
          '2026-12-01',
        ),
      );
      await pumpEventQueue();

      expect(bloc.state.reportes.map((r) => r.clave), [
        '2026-12-09',
        '2026-12-01',
      ]);
      expect(repo.descargados, ['diario/2026-12-01']);
      expect(
        bloc.state.nombrePdf,
        'historial_cambio_unidad_diario_2026-12-01.pdf',
      );
      expect(bloc.state.procesando, isFalse);
      await bloc.close();
    });

    test('un error al recuperar deja el mensaje y no descarga', () async {
      final repo = _FakeRepository(falloRecuperar: true);
      final bloc = _bloc(repo);

      bloc.add(
        const HistorialRecuperado(TipoHistorialCambioUnidad.mensual, '2026-12'),
      );
      await pumpEventQueue();

      expect(bloc.state.mensaje, 'El período aún no termina.');
      expect(repo.descargados, isEmpty);
      expect(bloc.state.pdf, isNull);
      await bloc.close();
    });
  });

  group('HistorialCambioUnidadView', () {
    testWidgets('muestra los guardados y abre el PDF de la vista previa', (
      tester,
    ) async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);
      final abiertos = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            // Igual que en la pantalla de cambio de unidad: la sección vive dentro de una
            // lista con scroll (AppScrollView).
            body: BlocProvider.value(
              value: bloc,
              child: ListView(
                children: [
                  HistorialCambioUnidadView(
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
      expect(abiertos.single, startsWith('historial_cambio_unidad_parcial_'));

      await tester.tap(find.byTooltip('Descargar PDF'));
      await _asentar(tester);
      expect(abiertos.last, 'historial_cambio_unidad_diario_2026-12-09.pdf');

      await tester.tap(find.text('Mensuales'));
      await _asentar(tester);
      expect(find.text('Noviembre 2026'), findsOneWidget);
      expect(find.text('Recuperar un mes'), findsOneWidget);
    });
  });
}
