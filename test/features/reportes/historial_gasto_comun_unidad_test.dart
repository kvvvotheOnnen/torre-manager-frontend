import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/api_exception.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/network/api_client.dart';
import 'package:torre_manager_frontend/features/reportes/data/datasources/reportes_remote_data_source.dart';
import 'package:torre_manager_frontend/features/reportes/data/models/unidad_reporte_dto.dart';
import 'package:torre_manager_frontend/features/reportes/data/repositories/reportes_repository_impl.dart';
import 'package:torre_manager_frontend/features/reportes/domain/entities/unidad_reporte.dart';
import 'package:torre_manager_frontend/features/reportes/domain/repositories/reportes_repository.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/generar_historial_gasto_comun_unidad_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/domain/usecases/listar_unidades_reporte_usecase.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/bloc/historial_gasto_comun_unidad_bloc.dart';
import 'package:torre_manager_frontend/features/reportes/presentation/widgets/historial_gasto_comun_unidad_view.dart';

const _unidad = UnidadReporte(id: '7', etiqueta: 'Torre A - 101');

class _FakeRepositorio implements ReportesRepository {
  _FakeRepositorio({this.falla});

  final Failure? falla;
  final pedidos = <String>[];

  @override
  Future<Either<Failure, List<UnidadReporte>>>
  listarUnidadesGastoComun() async =>
      const Right([_unidad, UnidadReporte(id: '8', etiqueta: 'Torre B - 202')]);

  @override
  Future<Either<Failure, List<int>>> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  }) async {
    pedidos.add('$unidadId $desde $hasta');
    final error = falla;
    return error != null ? Left(error) : const Right([37, 80, 68, 70]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Datasource que falla como el servidor: 422 con el JSON en bytes.
class _DataSourceQueFalla extends ReportesRemoteDataSource {
  _DataSourceQueFalla() : super(ApiClient(Dio()));

  @override
  Future<Uint8List> historialGastoComunUnidad(
    String unidadId, {
    required String desde,
    required String hasta,
  }) async {
    throw ApiException(
      422,
      utf8.encode(
        jsonEncode({
          'message': 'El historial abarca como máximo los últimos 36 meses.',
        }),
      ),
    );
  }
}

HistorialGastoComunUnidadBloc _bloc(_FakeRepositorio repo) =>
    HistorialGastoComunUnidadBloc(
      listarUnidades: ListarUnidadesReporteUseCase(repo),
      generar: GenerarHistorialGastoComunUnidadUseCase(repo),
      ahora: () => DateTime(2026, 12, 11),
    );

void main() {
  group('GenerarHistorialGastoComunUnidadUseCase.validar', () {
    final hoy = DateTime(2026, 12, 11);

    test('acepta hasta 36 meses contando el actual', () {
      expect(
        GenerarHistorialGastoComunUnidadUseCase.validar(
          desde: DateTime(2024, 1),
          hasta: DateTime(2026, 12),
          hoy: hoy,
        ),
        isNull,
      );
    });

    test('rechaza más de 36 meses, orden invertido y meses futuros', () {
      expect(
        GenerarHistorialGastoComunUnidadUseCase.validar(
          desde: DateTime(2023, 12),
          hasta: DateTime(2026, 12),
          hoy: hoy,
        ),
        contains('36 meses'),
      );
      expect(
        GenerarHistorialGastoComunUnidadUseCase.validar(
          desde: DateTime(2026, 6),
          hasta: DateTime(2026, 1),
          hoy: hoy,
        ),
        contains('posterior'),
      );
      expect(
        GenerarHistorialGastoComunUnidadUseCase.validar(
          desde: DateTime(2026, 10),
          hasta: DateTime(2027, 1),
          hoy: hoy,
        ),
        contains('aún no comienza'),
      );
    });

    test('un rango inválido no llega al servidor', () async {
      final repo = _FakeRepositorio();
      final resultado = await GenerarHistorialGastoComunUnidadUseCase(repo)
          .execute(
            unidadId: '7',
            desde: DateTime(2023, 1),
            hasta: DateTime(2026, 12),
            hoy: hoy,
          );

      expect(resultado.isLeft(), isTrue);
      expect(repo.pedidos, isEmpty);
    });
  });

  group('HistorialGastoComunUnidadBloc', () {
    test('carga las unidades y genera el PDF con su nombre', () async {
      final repo = _FakeRepositorio();
      final bloc = _bloc(repo);
      addTearDown(bloc.close);

      bloc.add(const UnidadesHistorialSolicitadas());
      await bloc.stream.firstWhere((s) => s.unidadesCargadas);
      expect(bloc.state.unidades, hasLength(2));

      bloc.add(
        HistorialUnidadSolicitado(
          unidad: _unidad,
          desde: DateTime(2026, 1),
          hasta: DateTime(2026, 12),
        ),
      );
      final estado = await bloc.stream.firstWhere((s) => s.pdf != null);

      expect(repo.pedidos, ['7 2026-01 2026-12']);
      expect(estado.generando, isFalse);
      expect(
        estado.nombrePdf,
        'historial-gasto-comun-torre-a-101-2026-01-a-2026-12.pdf',
      );
    });

    test('muestra el mensaje del servidor si falla', () async {
      final bloc = _bloc(
        _FakeRepositorio(falla: const ServerFailure('Unidad inexistente.')),
      );
      addTearDown(bloc.close);

      bloc.add(
        HistorialUnidadSolicitado(
          unidad: _unidad,
          desde: DateTime(2026, 1),
          hasta: DateTime(2026, 12),
        ),
      );
      final estado = await bloc.stream.firstWhere((s) => s.mensaje != null);

      expect(estado.mensaje, 'Unidad inexistente.');
      expect(estado.pdf, isNull);
      expect(estado.generando, isFalse);
    });
  });

  test(
    'el repositorio lee el mensaje de error de una descarga en bytes',
    () async {
      final repo = ReportesRepositoryImpl(_DataSourceQueFalla());

      final resultado = await repo.historialGastoComunUnidad(
        '7',
        desde: '2023-01',
        hasta: '2026-12',
      );

      expect(
        resultado.getLeft().toNullable()?.message,
        'El historial abarca como máximo los últimos 36 meses.',
      );
    },
  );

  test('el DTO usa el identificador si no hay etiqueta', () {
    final unidad = UnidadReporteDto.fromJson({'id': 9, 'identificador': '303'})
        .toEntity();

    expect(unidad, const UnidadReporte(id: '9', etiqueta: '303'));
  });

  testWidgets('la vista exige unidad y limita el rango a 36 meses', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _FakeRepositorio();
    final bloc = _bloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<HistorialGastoComunUnidadBloc>.value(
            value: bloc,
            child: SingleChildScrollView(
              child: HistorialGastoComunUnidadView(
                ahora: DateTime(2026, 12, 11),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    FilledButton boton() => tester.widget<FilledButton>(
      find.byKey(const Key('historial-unidad-generar')),
    );

    // Sin unidad elegida no se puede generar.
    expect(boton().onPressed, isNull);
    expect(find.text('Enero 2026'), findsOneWidget);
    expect(find.text('Diciembre 2026'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('historial-unidad-buscar')),
      'torre a',
    );
    await tester.pumpAndSettle();
    expect(find.text('Torre B - 202'), findsNothing);
    await tester.tap(find.text('Torre A - 101').last);
    await tester.pumpAndSettle();
    expect(boton().onPressed, isNotNull);

    // El atajo de 36 meses llega al tope y no más atrás.
    await tester.tap(find.text('Últimos 36 meses'));
    await tester.pumpAndSettle();
    expect(find.text('Enero 2024'), findsOneWidget);

    await tester.tap(find.byKey(const Key('historial-unidad-generar')));
    await tester.pumpAndSettle();
    expect(repo.pedidos, ['7 2024-01 2026-12']);
  });
}
