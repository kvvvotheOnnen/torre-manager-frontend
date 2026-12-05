import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/empleados/domain/entities/empleado.dart';
import 'package:torre_manager_frontend/features/empleados/domain/entities/empleado_historial.dart';
import 'package:torre_manager_frontend/features/empleados/domain/repositories/empleados_repository.dart';
import 'package:torre_manager_frontend/features/empleados/domain/usecases/actualizar_sueldo_empleado_usecase.dart';
import 'package:torre_manager_frontend/features/empleados/domain/usecases/crear_empleado_usecase.dart';
import 'package:torre_manager_frontend/features/empleados/domain/usecases/eliminar_empleado_usecase.dart';
import 'package:torre_manager_frontend/features/empleados/domain/usecases/listar_empleados_usecase.dart';
import 'package:torre_manager_frontend/features/empleados/domain/usecases/listar_historial_empleados_usecase.dart';
import 'package:torre_manager_frontend/features/empleados/presentation/bloc/empleados_bloc.dart';

final _fecha = DateTime(2026, 12, 4, 10);

class _FakeRepository implements EmpleadosRepository {
  _FakeRepository({this.failure});

  final Failure? failure;
  final List<Empleado> empleados = [];
  final List<EmpleadoHistorial> historial = [];
  int _secuencia = 0;

  @override
  Future<Either<Failure, List<Empleado>>> listar() async {
    final error = failure;
    if (error != null) return Left(error);
    return Right([...empleados]);
  }

  @override
  Future<Either<Failure, List<EmpleadoHistorial>>> listarHistorial() async {
    final error = failure;
    if (error != null) return Left(error);
    return Right([...historial]);
  }

  @override
  Future<Either<Failure, Empleado>> crear({
    required String nombreCompleto,
    required String ocupacion,
    required String rut,
    required String telefono,
    required String telefonoEmergencia,
  }) async {
    final error = failure;
    if (error != null) return Left(error);

    _secuencia++;
    final empleado = Empleado(
      id: '$_secuencia',
      nombreCompleto: nombreCompleto,
      ocupacion: ocupacion,
      rut: rut,
      telefono: telefono,
      telefonoEmergencia: telefonoEmergencia,
      sueldoBruto: null,
      creadoEn: _fecha,
      actualizadoEn: _fecha,
    );
    empleados.add(empleado);
    historial.insert(
      0,
      EmpleadoHistorial(
        id: 'h$_secuencia',
        empleadoId: empleado.id,
        empleadoNombre: nombreCompleto,
        empleadoRut: rut,
        accion: TipoAccionEmpleado.creado,
        sueldoAnterior: null,
        sueldoNuevo: null,
        usuarioNombre: 'Admin',
        creadoEn: _fecha,
      ),
    );
    return Right(empleado);
  }

  @override
  Future<Either<Failure, Empleado>> actualizarSueldo({
    required String id,
    required int sueldoBruto,
  }) async {
    final error = failure;
    if (error != null) return Left(error);

    final indice = empleados.indexWhere((empleado) => empleado.id == id);
    final anterior = empleados[indice];
    final actualizado = Empleado(
      id: anterior.id,
      nombreCompleto: anterior.nombreCompleto,
      ocupacion: anterior.ocupacion,
      rut: anterior.rut,
      telefono: anterior.telefono,
      telefonoEmergencia: anterior.telefonoEmergencia,
      sueldoBruto: sueldoBruto,
      creadoEn: anterior.creadoEn,
      actualizadoEn: _fecha,
    );
    empleados[indice] = actualizado;
    historial.insert(
      0,
      EmpleadoHistorial(
        id: 'hs${historial.length + 1}',
        empleadoId: id,
        empleadoNombre: anterior.nombreCompleto,
        empleadoRut: anterior.rut,
        accion: TipoAccionEmpleado.sueldoActualizado,
        sueldoAnterior: anterior.sueldoBruto,
        sueldoNuevo: sueldoBruto,
        usuarioNombre: 'Admin',
        creadoEn: _fecha,
      ),
    );
    return Right(actualizado);
  }

  @override
  Future<Either<Failure, void>> eliminar(String id) async {
    final error = failure;
    if (error != null) return Left(error);

    final indice = empleados.indexWhere((empleado) => empleado.id == id);
    final eliminado = empleados.removeAt(indice);
    historial.insert(
      0,
      EmpleadoHistorial(
        id: 'he${historial.length + 1}',
        empleadoId: null,
        empleadoNombre: eliminado.nombreCompleto,
        empleadoRut: eliminado.rut,
        accion: TipoAccionEmpleado.eliminado,
        sueldoAnterior: eliminado.sueldoBruto,
        sueldoNuevo: null,
        usuarioNombre: 'Admin',
        creadoEn: _fecha,
      ),
    );
    return const Right(null);
  }
}

EmpleadosBloc _bloc(_FakeRepository repository) {
  return EmpleadosBloc(
    listar: ListarEmpleadosUseCase(repository),
    crear: CrearEmpleadoUseCase(repository),
    actualizarSueldo: ActualizarSueldoEmpleadoUseCase(repository),
    eliminar: EliminarEmpleadoUseCase(repository),
    listarHistorial: ListarHistorialEmpleadosUseCase(repository),
  );
}

void main() {
  test('carga trabajadores e historial', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);

    final esperado = expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>()
            .having((s) => s.status, 'status', EmpleadosStatus.cargado)
            .having((s) => s.empleados, 'empleados', isEmpty),
      ),
    );

    bloc.add(const EmpleadosSolicitados());
    await esperado;

    expect(bloc.state.vista, VistaEmpleados.trabajadores);
  });

  test('crea un trabajador y recarga el historial', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);

    bloc.add(const EmpleadosSolicitados());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having(
          (s) => s.status,
          'status',
          EmpleadosStatus.cargado,
        ),
      ),
    );

    bloc.add(
      const CrearEmpleadoSolicitado(
        nombreCompleto: 'María Pérez',
        ocupacion: 'Personal de limpieza',
        rut: '12345678-5',
        telefono: '999999999',
        telefonoEmergencia: '888888888',
      ),
    );

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>()
            .having((s) => s.empleados.length, 'empleados', 1)
            .having((s) => s.historial.length, 'historial', 1),
      ),
    );

    expect(bloc.state.empleados.single.nombreCompleto, 'María Pérez');
    expect(bloc.state.historial.single.accion, TipoAccionEmpleado.creado);
  });

  test('actualiza el sueldo y conserva el historial', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);

    bloc.add(const EmpleadosSolicitados());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having(
          (s) => s.status,
          'status',
          EmpleadosStatus.cargado,
        ),
      ),
    );

    bloc.add(
      const CrearEmpleadoSolicitado(
        nombreCompleto: 'María Pérez',
        ocupacion: 'Personal de limpieza',
        rut: '12345678-5',
        telefono: '999999999',
        telefonoEmergencia: '888888888',
      ),
    );
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having((s) => s.empleados.length, 'empleados', 1),
      ),
    );

    final id = bloc.state.empleados.single.id;

    bloc.add(SueldoEmpleadoActualizado(id: id, sueldoBruto: 550000));

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having(
          (s) => s.empleados.single.sueldoBruto,
          'sueldo',
          550000,
        ),
      ),
    );

    expect(bloc.state.historial.first.sueldoNuevo, 550000);
  });

  test('elimina un trabajador y lo quita del listado', () async {
    final repository = _FakeRepository();
    final bloc = _bloc(repository);

    bloc.add(const EmpleadosSolicitados());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having(
          (s) => s.status,
          'status',
          EmpleadosStatus.cargado,
        ),
      ),
    );

    bloc.add(
      const CrearEmpleadoSolicitado(
        nombreCompleto: 'María Pérez',
        ocupacion: 'Personal de limpieza',
        rut: '12345678-5',
        telefono: '999999999',
        telefonoEmergencia: '888888888',
      ),
    );
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>().having((s) => s.empleados.length, 'empleados', 1),
      ),
    );

    final id = bloc.state.empleados.single.id;
    bloc.add(EmpleadoEliminadoSolicitado(id));

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>()
            .having((s) => s.empleados, 'empleados', isEmpty)
            .having(
              (s) => s.historial.first.accion,
              'accion',
              TipoAccionEmpleado.eliminado,
            ),
      ),
    );
  });

  test('expone el error de carga', () async {
    final bloc = _bloc(
      _FakeRepository(failure: const ServerFailure('No disponible.')),
    );

    final esperado = expectLater(
      bloc.stream,
      emitsThrough(
        isA<EmpleadosState>()
            .having((s) => s.status, 'status', EmpleadosStatus.error)
            .having((s) => s.mensaje, 'mensaje', 'No disponible.'),
      ),
    );

    bloc.add(const EmpleadosSolicitados());
    await esperado;
  });

  test('cambia entre trabajadores e historial', () async {
    final bloc = _bloc(_FakeRepository());

    final esperado = expectLater(
      bloc.stream,
      emits(
        isA<EmpleadosState>().having(
          (s) => s.vista,
          'vista',
          VistaEmpleados.historial,
        ),
      ),
    );

    bloc.add(const VistaEmpleadosCambiada(VistaEmpleados.historial));
    await esperado;

    expect(bloc.state.vista, VistaEmpleados.historial);
  });
}
