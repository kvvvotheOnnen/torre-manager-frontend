import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/data/models/historial_pdf_solicitudes_dto.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/entities/historial_pdf_solicitudes.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/repositories/historial_pdf_solicitudes_repository.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/usecases/descargar_historial_pdf_solicitudes_usecase.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/usecases/listar_historial_pdf_solicitudes_usecase.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/usecases/recuperar_historial_pdf_solicitudes_usecase.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/domain/usecases/vista_previa_historial_pdf_solicitudes_usecase.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/presentation/bloc/historial_pdf_solicitudes_bloc.dart';
import 'package:torre_manager_frontend/features/solicitudes_residente/presentation/widgets/historial_pdf_solicitudes_view.dart';

const _pdf = [0x25, 0x50, 0x44, 0x46];

const _diario = HistorialPdfSolicitudesGuardado(
  tipo: TipoHistorialPdfSolicitudes.diario,
  clave: '2026-12-09',
  tamano: 2048,
);

const _mensual = HistorialPdfSolicitudesGuardado(
  tipo: TipoHistorialPdfSolicitudes.mensual,
  clave: '2026-11',
);

class _FakeRepository implements HistorialPdfSolicitudesRepository {
  _FakeRepository({this.falloRecuperar = false});

  final bool falloRecuperar;
  final tiposListados = <TipoHistorialPdfSolicitudes?>[];
  final descargados = <String>[];
  int vistasPrevias = 0;

  @override
  Future<Either<Failure, List<HistorialPdfSolicitudesGuardado>>> listar({
    TipoHistorialPdfSolicitudes? tipo,
  }) async {
    tiposListados.add(tipo);
    return Right(
      tipo == TipoHistorialPdfSolicitudes.mensual ? [_mensual] : [_diario],
    );
  }

  @override
  Future<Either<Failure, HistorialPdfSolicitudesGuardado>> recuperar(
    TipoHistorialPdfSolicitudes tipo,
    String clave,
  ) async {
    if (falloRecuperar) {
      return const Left(ServerFailure('El período aún no termina.'));
    }
    return Right(HistorialPdfSolicitudesGuardado(tipo: tipo, clave: clave));
  }

  @override
  Future<Either<Failure, List<int>>> descargar(
    TipoHistorialPdfSolicitudes tipo,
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

HistorialPdfSolicitudesBloc _bloc(_FakeRepository repo) =>
    HistorialPdfSolicitudesBloc(
      listar: ListarHistorialPdfSolicitudesUseCase(repo),
      recuperar: RecuperarHistorialPdfSolicitudesUseCase(repo),
      descargar: DescargarHistorialPdfSolicitudesUseCase(repo),
      vistaPrevia: VistaPreviaHistorialPdfSolicitudesUseCase(repo),
    );

Future<void> _asentar(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('HistorialPdfSolicitudesDto', () {
    test('convierte el JSON en la entidad', () {
      final entidad = HistorialPdfSolicitudesDto.fromJson({
        'tipo': 'mensual',
        'clave': '2026-11',
        'tamano': '1024',
        'generado_en': '2026-12-01T03:30:00+00:00',
      }).toEntity();

      expect(entidad.tipo, TipoHistorialPdfSolicitudes.mensual);
      expect(entidad.clave, '2026-11');
      expect(entidad.tamano, 1024);
      expect(entidad.generadoEn, isNotNull);
    });
  });

  group('HistorialPdfSolicitudesBloc', () {
    test('lista por tipo y recarga al cambiar el filtro', () async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);

      bloc.add(const HistorialSolicitado());
      await pumpEventQueue();
      expect(bloc.state.reportes, [_diario]);

      bloc.add(
        const TipoHistorialCambiado(TipoHistorialPdfSolicitudes.mensual),
      );
      await pumpEventQueue();

      expect(repo.tiposListados, [
        TipoHistorialPdfSolicitudes.diario,
        TipoHistorialPdfSolicitudes.mensual,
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
        startsWith('historial_pdf_solicitudes_parcial_'),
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
          TipoHistorialPdfSolicitudes.diario,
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
        'historial_pdf_solicitudes_diario_2026-12-01.pdf',
      );
      expect(bloc.state.procesando, isFalse);
      await bloc.close();
    });

    test('un error al recuperar deja el mensaje y no descarga', () async {
      final repo = _FakeRepository(falloRecuperar: true);
      final bloc = _bloc(repo);

      bloc.add(
        const HistorialRecuperado(
          TipoHistorialPdfSolicitudes.mensual,
          '2026-12',
        ),
      );
      await pumpEventQueue();

      expect(bloc.state.mensaje, 'El período aún no termina.');
      expect(repo.descargados, isEmpty);
      expect(bloc.state.pdf, isNull);
      await bloc.close();
    });
  });

  group('HistorialPdfSolicitudesView', () {
    testWidgets('muestra los guardados y abre el PDF de la vista previa', (
      tester,
    ) async {
      final repo = _FakeRepository();
      final bloc = _bloc(repo);
      final abiertos = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            // Igual que en la pantalla de gestión de residentes: la sección vive dentro de una
            // lista con scroll (AppScrollView).
            body: BlocProvider.value(
              value: bloc,
              child: ListView(
                children: [
                  HistorialPdfSolicitudesView(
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
      expect(abiertos.single, startsWith('historial_pdf_solicitudes_parcial_'));

      await tester.tap(find.byTooltip('Descargar PDF'));
      await _asentar(tester);
      expect(abiertos.last, 'historial_pdf_solicitudes_diario_2026-12-09.pdf');

      await tester.tap(find.text('Mensuales'));
      await _asentar(tester);
      expect(find.text('Noviembre 2026'), findsOneWidget);
      expect(find.text('Recuperar un mes'), findsOneWidget);
    });
  });
}
