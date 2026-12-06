// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/empleado.dart';
import '../../domain/entities/empleado_historial.dart';
import '../../domain/usecases/actualizar_sueldo_empleado_usecase.dart';
import '../../domain/usecases/crear_empleado_usecase.dart';
import '../../domain/usecases/eliminar_empleado_usecase.dart';
import '../../domain/usecases/listar_empleados_usecase.dart';
import '../../domain/usecases/listar_historial_empleados_usecase.dart';

enum VistaEmpleados { trabajadores, historial }

sealed class EmpleadosEvent extends Equatable {
  const EmpleadosEvent();

  @override
  List<Object?> get props => [];
}

final class EmpleadosSolicitados extends EmpleadosEvent {
  const EmpleadosSolicitados();
}

final class VistaEmpleadosCambiada extends EmpleadosEvent {
  const VistaEmpleadosCambiada(this.vista);

  final VistaEmpleados vista;

  @override
  List<Object?> get props => [vista];
}

final class CrearEmpleadoSolicitado extends EmpleadosEvent {
  const CrearEmpleadoSolicitado({
    required this.nombreCompleto,
    required this.ocupacion,
    required this.rut,
    required this.telefono,
    required this.telefonoEmergencia,
  });

  final String nombreCompleto;
  final String ocupacion;
  final String rut;
  final String telefono;
  final String telefonoEmergencia;

  @override
  List<Object?> get props => [
    nombreCompleto,
    ocupacion,
    rut,
    telefono,
    telefonoEmergencia,
  ];
}

final class SueldoEmpleadoActualizado extends EmpleadosEvent {
  const SueldoEmpleadoActualizado({
    required this.id,
    required this.sueldoBruto,
  });

  final String id;
  final int sueldoBruto;

  @override
  List<Object?> get props => [id, sueldoBruto];
}

final class EmpleadoEliminadoSolicitado extends EmpleadosEvent {
  const EmpleadoEliminadoSolicitado(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class MensajeEmpleadosConsumido extends EmpleadosEvent {
  const MensajeEmpleadosConsumido();
}

enum EmpleadosStatus { inicial, cargando, cargado, error }

class EmpleadosState extends Equatable {
  const EmpleadosState({
    this.status = EmpleadosStatus.inicial,
    this.empleados = const [],
    this.historial = const [],
    this.vista = VistaEmpleados.trabajadores,
    this.mensaje,
    this.guardando = false,
    this.actualizandoSueldo = false,
    this.eliminando = false,
  });

  final EmpleadosStatus status;
  final List<Empleado> empleados;
  final List<EmpleadoHistorial> historial;
  final VistaEmpleados vista;
  final String? mensaje;
  final bool guardando;
  final bool actualizandoSueldo;
  final bool eliminando;

  bool get cargando => status == EmpleadosStatus.cargando;
  bool get tieneError => status == EmpleadosStatus.error;
  bool get ocupado => guardando || actualizandoSueldo || eliminando;

  EmpleadosState copyWith({
    EmpleadosStatus? status,
    List<Empleado>? empleados,
    List<EmpleadoHistorial>? historial,
    VistaEmpleados? vista,
    String? mensaje,
    bool limpiarMensaje = false,
    bool? guardando,
    bool? actualizandoSueldo,
    bool? eliminando,
  }) {
    return EmpleadosState(
      status: status ?? this.status,
      empleados: empleados ?? this.empleados,
      historial: historial ?? this.historial,
      vista: vista ?? this.vista,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      guardando: guardando ?? this.guardando,
      actualizandoSueldo: actualizandoSueldo ?? this.actualizandoSueldo,
      eliminando: eliminando ?? this.eliminando,
    );
  }

  @override
  List<Object?> get props => [
    status,
    empleados,
    historial,
    vista,
    mensaje,
    guardando,
    actualizandoSueldo,
    eliminando,
  ];
}

class EmpleadosBloc extends Bloc<EmpleadosEvent, EmpleadosState> {
  EmpleadosBloc({
    required ListarEmpleadosUseCase listar,
    required CrearEmpleadoUseCase crear,
    required ActualizarSueldoEmpleadoUseCase actualizarSueldo,
    required EliminarEmpleadoUseCase eliminar,
    required ListarHistorialEmpleadosUseCase listarHistorial,
  }) : _listar = listar,
       _crear = crear,
       _actualizarSueldo = actualizarSueldo,
       _eliminar = eliminar,
       _listarHistorial = listarHistorial,
       super(const EmpleadosState()) {
    on<EmpleadosSolicitados>(_cargar);
    on<VistaEmpleadosCambiada>(
      (event, emit) => emit(state.copyWith(vista: event.vista)),
    );
    on<CrearEmpleadoSolicitado>(_crearEmpleado);
    on<SueldoEmpleadoActualizado>(_actualizarSueldoEmpleado);
    on<EmpleadoEliminadoSolicitado>(_eliminarEmpleado);
    on<MensajeEmpleadosConsumido>(
      (event, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarEmpleadosUseCase _listar;
  final CrearEmpleadoUseCase _crear;
  final ActualizarSueldoEmpleadoUseCase _actualizarSueldo;
  final EliminarEmpleadoUseCase _eliminar;
  final ListarHistorialEmpleadosUseCase _listarHistorial;

  Future<void> _cargar(
    EmpleadosSolicitados event,
    Emitter<EmpleadosState> emit,
  ) async {
    emit(state.copyWith(status: EmpleadosStatus.cargando));

    final empleados = await _listar();
    final historial = await _listarHistorial();

    empleados.fold(
      (failure) => emit(
        state.copyWith(status: EmpleadosStatus.error, mensaje: failure.message),
      ),
      (lista) {
        historial.fold(
          (failure) => emit(
            state.copyWith(
              status: EmpleadosStatus.error,
              empleados: lista,
              mensaje: failure.message,
            ),
          ),
          (registros) => emit(
            state.copyWith(
              status: EmpleadosStatus.cargado,
              empleados: lista,
              historial: registros,
            ),
          ),
        );
      },
    );
  }

  Future<void> _crearEmpleado(
    CrearEmpleadoSolicitado event,
    Emitter<EmpleadosState> emit,
  ) async {
    emit(state.copyWith(guardando: true));

    final result = await _crear(
      nombreCompleto: event.nombreCompleto,
      ocupacion: event.ocupacion,
      rut: event.rut,
      telefono: event.telefono,
      telefonoEmergencia: event.telefonoEmergencia,
    );

    await result.fold(
      (failure) async =>
          emit(state.copyWith(guardando: false, mensaje: failure.message)),
      (_) async {
        emit(
          state.copyWith(
            guardando: false,
            mensaje: 'Trabajador registrado correctamente.',
          ),
        );
        await _recargar(emit);
      },
    );
  }

  Future<void> _actualizarSueldoEmpleado(
    SueldoEmpleadoActualizado event,
    Emitter<EmpleadosState> emit,
  ) async {
    emit(state.copyWith(actualizandoSueldo: true));

    final result = await _actualizarSueldo(
      id: event.id,
      sueldoBruto: event.sueldoBruto,
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(actualizandoSueldo: false, mensaje: failure.message),
      ),
      (_) async {
        emit(
          state.copyWith(
            actualizandoSueldo: false,
            mensaje: 'Sueldo actualizado correctamente.',
          ),
        );
        await _recargar(emit);
      },
    );
  }

  Future<void> _eliminarEmpleado(
    EmpleadoEliminadoSolicitado event,
    Emitter<EmpleadosState> emit,
  ) async {
    emit(state.copyWith(eliminando: true));

    final result = await _eliminar(event.id);

    await result.fold(
      (failure) async =>
          emit(state.copyWith(eliminando: false, mensaje: failure.message)),
      (_) async {
        emit(
          state.copyWith(
            eliminando: false,
            mensaje: 'Trabajador eliminado correctamente.',
          ),
        );
        await _recargar(emit);
      },
    );
  }

  Future<void> _recargar(Emitter<EmpleadosState> emit) async {
    final empleados = await _listar();
    final historial = await _listarHistorial();

    empleados.fold(
      (failure) => emit(state.copyWith(mensaje: failure.message)),
      (lista) {
        historial.fold(
          (failure) =>
              emit(state.copyWith(empleados: lista, mensaje: failure.message)),
          (registros) => emit(
            state.copyWith(
              status: EmpleadosStatus.cargado,
              empleados: lista,
              historial: registros,
            ),
          ),
        );
      },
    );
  }
}
