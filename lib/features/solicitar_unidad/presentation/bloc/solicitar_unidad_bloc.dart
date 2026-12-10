import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../registro_residente/domain/entities/registro_residente.dart';
import '../../domain/entities/solicitud_unidad.dart';
import '../../domain/usecases/enviar_solicitud_unidad_usecase.dart';
import '../../domain/usecases/listar_proyectos_solicitud_unidad_usecase.dart';
import '../../domain/usecases/listar_unidades_disponibles_usecase.dart';

sealed class SolicitarUnidadEvent extends Equatable {
  const SolicitarUnidadEvent();

  @override
  List<Object?> get props => [];
}

/// Abre el formulario: limpia el estado previo y carga los proyectos.
class SolicitarUnidadIniciada extends SolicitarUnidadEvent {
  const SolicitarUnidadIniciada();
}

class SolicitarUnidadTipoCambiado extends SolicitarUnidadEvent {
  const SolicitarUnidadTipoCambiado(this.tipo);

  final TipoVinculoRegistro tipo;

  @override
  List<Object?> get props => [tipo];
}

class SolicitarUnidadProyectoCambiado extends SolicitarUnidadEvent {
  const SolicitarUnidadProyectoCambiado(this.proyecto);

  final ProyectoRegistro proyecto;

  @override
  List<Object?> get props => [proyecto];
}

class SolicitarUnidadUnidadCambiada extends SolicitarUnidadEvent {
  const SolicitarUnidadUnidadCambiada(this.unidad);

  final UnidadRegistro unidad;

  @override
  List<Object?> get props => [unidad];
}

class SolicitarUnidadEnviada extends SolicitarUnidadEvent {
  const SolicitarUnidadEnviada();
}

class SolicitarUnidadState extends Equatable {
  const SolicitarUnidadState({
    this.tipo = TipoVinculoRegistro.propietario,
    this.cargandoProyectos = false,
    this.cargandoUnidades = false,
    this.enviando = false,
    this.enviado = false,
    this.proyectos = const [],
    this.unidades = const [],
    this.proyecto,
    this.unidad,
    this.mensajeExito,
    this.error,
  });

  final TipoVinculoRegistro tipo;
  final bool cargandoProyectos;
  final bool cargandoUnidades;
  final bool enviando;
  final bool enviado;
  final List<ProyectoRegistro> proyectos;
  final List<UnidadRegistro> unidades;
  final ProyectoRegistro? proyecto;
  final UnidadRegistro? unidad;
  final String? mensajeExito;
  final String? error;

  bool get puedeEnviar =>
      proyecto != null && unidad != null && !enviando && !enviado;

  SolicitarUnidadState copyWith({
    TipoVinculoRegistro? tipo,
    bool? cargandoProyectos,
    bool? cargandoUnidades,
    bool? enviando,
    bool? enviado,
    List<ProyectoRegistro>? proyectos,
    List<UnidadRegistro>? unidades,
    ProyectoRegistro? proyecto,
    UnidadRegistro? unidad,
    String? mensajeExito,
    String? error,
    bool limpiarUnidad = false,
    bool limpiarError = false,
  }) {
    return SolicitarUnidadState(
      tipo: tipo ?? this.tipo,
      cargandoProyectos: cargandoProyectos ?? this.cargandoProyectos,
      cargandoUnidades: cargandoUnidades ?? this.cargandoUnidades,
      enviando: enviando ?? this.enviando,
      enviado: enviado ?? this.enviado,
      proyectos: proyectos ?? this.proyectos,
      unidades: unidades ?? this.unidades,
      proyecto: proyecto ?? this.proyecto,
      unidad: limpiarUnidad ? null : (unidad ?? this.unidad),
      mensajeExito: mensajeExito ?? this.mensajeExito,
      error: limpiarError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    tipo,
    cargandoProyectos,
    cargandoUnidades,
    enviando,
    enviado,
    proyectos,
    unidades,
    proyecto,
    unidad,
    mensajeExito,
    error,
  ];
}

class SolicitarUnidadBloc
    extends Bloc<SolicitarUnidadEvent, SolicitarUnidadState> {
  SolicitarUnidadBloc({
    required ListarProyectosSolicitudUnidadUseCase listarProyectosUseCase,
    required ListarUnidadesDisponiblesUseCase listarUnidadesUseCase,
    required EnviarSolicitudUnidadUseCase enviarUseCase,
  }) : _listarProyectos = listarProyectosUseCase,
       _listarUnidades = listarUnidadesUseCase,
       _enviar = enviarUseCase,
       super(const SolicitarUnidadState()) {
    on<SolicitarUnidadIniciada>(_onIniciada);
    on<SolicitarUnidadTipoCambiado>(_onTipo);
    on<SolicitarUnidadProyectoCambiado>(_onProyecto);
    on<SolicitarUnidadUnidadCambiada>(
      (event, emit) => emit(state.copyWith(unidad: event.unidad)),
    );
    on<SolicitarUnidadEnviada>(_onEnviada);
  }

  final ListarProyectosSolicitudUnidadUseCase _listarProyectos;
  final ListarUnidadesDisponiblesUseCase _listarUnidades;
  final EnviarSolicitudUnidadUseCase _enviar;

  Future<void> _onIniciada(
    SolicitarUnidadIniciada event,
    Emitter<SolicitarUnidadState> emit,
  ) async {
    emit(const SolicitarUnidadState(cargandoProyectos: true));

    final result = await _listarProyectos();

    result.fold(
      (failure) => emit(
        state.copyWith(cargandoProyectos: false, error: failure.message),
      ),
      (proyectos) =>
          emit(state.copyWith(cargandoProyectos: false, proyectos: proyectos)),
    );
  }

  Future<void> _onTipo(
    SolicitarUnidadTipoCambiado event,
    Emitter<SolicitarUnidadState> emit,
  ) async {
    if (event.tipo == state.tipo) return;

    emit(state.copyWith(tipo: event.tipo, limpiarUnidad: true));
    await _cargarUnidades(emit);
  }

  Future<void> _onProyecto(
    SolicitarUnidadProyectoCambiado event,
    Emitter<SolicitarUnidadState> emit,
  ) async {
    emit(state.copyWith(proyecto: event.proyecto, limpiarUnidad: true));
    await _cargarUnidades(emit);
  }

  /// La disponibilidad depende del tipo pedido, así que se recarga al
  /// cambiar el proyecto o el tipo.
  Future<void> _cargarUnidades(Emitter<SolicitarUnidadState> emit) async {
    final proyecto = state.proyecto;
    if (proyecto == null) return;

    emit(
      state.copyWith(
        cargandoUnidades: true,
        unidades: const [],
        limpiarError: true,
      ),
    );

    final result = await _listarUnidades(proyecto.id, state.tipo);

    result.fold(
      (failure) =>
          emit(state.copyWith(cargandoUnidades: false, error: failure.message)),
      (unidades) =>
          emit(state.copyWith(cargandoUnidades: false, unidades: unidades)),
    );
  }

  Future<void> _onEnviada(
    SolicitarUnidadEnviada event,
    Emitter<SolicitarUnidadState> emit,
  ) async {
    final proyecto = state.proyecto;
    final unidad = state.unidad;
    if (proyecto == null || unidad == null || state.enviando) return;

    emit(state.copyWith(enviando: true, limpiarError: true));

    final result = await _enviar(
      SolicitudUnidad(
        proyectoId: proyecto.id,
        unidadPrincipalId: unidad.id,
        tipoVinculo: state.tipo,
      ),
    );

    result.fold(
      (failure) =>
          emit(state.copyWith(enviando: false, error: failure.message)),
      (mensaje) => emit(
        state.copyWith(enviando: false, enviado: true, mensajeExito: mensaje),
      ),
    );
  }
}
