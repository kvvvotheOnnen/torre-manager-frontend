// The constructor exposes readable public named parameters while keeping the
// injected use cases private.
// ignore_for_file: prefer_initializing_formals

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/adjunto_comunicado.dart';
import '../../domain/entities/comunicado.dart';
import '../../domain/entities/tipo_comunicado.dart';
import '../../domain/usecases/crear_comunicado_usecase.dart';
import '../../domain/usecases/eliminar_comunicado_usecase.dart';
import '../../domain/usecases/listar_alertas_comunicados_usecase.dart';
import '../../domain/usecases/listar_historial_comunicados_usecase.dart';
import '../../domain/usecases/listar_noticias_comunicados_usecase.dart';
import '../../domain/usecases/resolver_comunicado_usecase.dart';

enum ComunicadosStatus { inicial, cargando, cargado, error }

enum VistaComunicados { tablero, gestion }

class ComunicadosSolicitados extends Equatable {
  const ComunicadosSolicitados({required this.esGestor});

  final bool esGestor;

  @override
  List<Object?> get props => [esGestor];
}

class ComunicadosRefrescadas extends Equatable {
  const ComunicadosRefrescadas();

  @override
  List<Object?> get props => [];
}

class VistaComunicadosCambiada extends Equatable {
  const VistaComunicadosCambiada(this.vista);

  final VistaComunicados vista;

  @override
  List<Object?> get props => [vista];
}

class CategoriaComunicadosCambiada extends Equatable {
  const CategoriaComunicadosCambiada(this.categoria);

  final CategoriaComunicado? categoria;

  @override
  List<Object?> get props => [categoria];
}

class ComunicadoCreadoSolicitado extends Equatable {
  const ComunicadoCreadoSolicitado({
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.categoria,
    required this.destinatarios,
    this.adjunto,
  });

  final TipoComunicado tipo;
  final String titulo;
  final String mensaje;
  final CategoriaComunicado categoria;
  final DestinatariosComunicado destinatarios;
  final AdjuntoComunicado? adjunto;

  @override
  List<Object?> get props => [
    tipo,
    titulo,
    mensaje,
    categoria,
    destinatarios,
    adjunto,
  ];
}

class ComunicadoResolverSolicitado extends Equatable {
  const ComunicadoResolverSolicitado(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class ComunicadoEliminarSolicitado extends Equatable {
  const ComunicadoEliminarSolicitado(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class AlertaComunicadoOcultada extends Equatable {
  const AlertaComunicadoOcultada(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

class MensajeComunicadosConsumido extends Equatable {
  const MensajeComunicadosConsumido();

  @override
  List<Object?> get props => [];
}

class ComunicadosState extends Equatable {
  const ComunicadosState({
    this.status = ComunicadosStatus.inicial,
    this.vista = VistaComunicados.tablero,
    this.alertas = const [],
    this.noticias = const [],
    this.historial = const [],
    this.categoria,
    this.esGestor = false,
    this.creando = false,
    this.procesandoId,
    this.mensaje,
    this.alertasOcultas = const {},
  });

  final ComunicadosStatus status;
  final VistaComunicados vista;
  final List<Comunicado> alertas;
  final List<Comunicado> noticias;
  final List<Comunicado> historial;
  final CategoriaComunicado? categoria;
  final bool esGestor;
  final bool creando;
  final String? procesandoId;
  final String? mensaje;
  final Set<String> alertasOcultas;

  bool get cargando => status == ComunicadosStatus.cargando;
  bool get tieneError => status == ComunicadosStatus.error;
  bool get ocupado => creando || procesandoId != null;

  List<Comunicado> get alertasVisibles =>
      alertas.where((alerta) => !alertasOcultas.contains(alerta.id)).toList();

  List<Comunicado> get noticiasFiltradas {
    final filtro = categoria;
    if (filtro == null) return noticias;
    return noticias.where((noticia) => noticia.categoria == filtro).toList();
  }

  List<Comunicado> get historialPendiente => historial
      .where((comunicado) => comunicado.puedeResolver)
      .toList();

  ComunicadosState copyWith({
    ComunicadosStatus? status,
    VistaComunicados? vista,
    List<Comunicado>? alertas,
    List<Comunicado>? noticias,
    List<Comunicado>? historial,
    Object? categoria = _sinCambio,
    bool? esGestor,
    bool? creando,
    String? procesandoId,
    bool limpiarProcesando = false,
    String? mensaje,
    bool limpiarMensaje = false,
    Set<String>? alertasOcultas,
  }) {
    return ComunicadosState(
      status: status ?? this.status,
      vista: vista ?? this.vista,
      alertas: alertas ?? this.alertas,
      noticias: noticias ?? this.noticias,
      historial: historial ?? this.historial,
      categoria: identical(categoria, _sinCambio)
          ? this.categoria
          : categoria as CategoriaComunicado?,
      esGestor: esGestor ?? this.esGestor,
      creando: creando ?? this.creando,
      procesandoId: limpiarProcesando
          ? null
          : (procesandoId ?? this.procesandoId),
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      alertasOcultas: alertasOcultas ?? this.alertasOcultas,
    );
  }

  @override
  List<Object?> get props => [
    status,
    vista,
    alertas,
    noticias,
    historial,
    categoria,
    esGestor,
    creando,
    procesandoId,
    mensaje,
    alertasOcultas,
  ];
}

const Object _sinCambio = Object();

class ComunicadosBloc extends Bloc<Object, ComunicadosState> {
  ComunicadosBloc({
    required ListarAlertasComunicadosUseCase listarAlertas,
    required ListarNoticiasComunicadosUseCase listarNoticias,
    required ListarHistorialComunicadosUseCase listarHistorial,
    required CrearComunicadoUseCase crear,
    required ResolverComunicadoUseCase resolver,
    required EliminarComunicadoUseCase eliminar,
  }) : _listarAlertas = listarAlertas,
       _listarNoticias = listarNoticias,
       _listarHistorial = listarHistorial,
       _crear = crear,
       _resolver = resolver,
       _eliminar = eliminar,
       super(const ComunicadosState()) {
    on<ComunicadosSolicitados>(_solicitar);
    on<ComunicadosRefrescadas>(_refrescar);
    on<VistaComunicadosCambiada>(_cambiarVista);
    on<CategoriaComunicadosCambiada>(_cambiarCategoria);
    on<ComunicadoCreadoSolicitado>(_crearComunicado);
    on<ComunicadoResolverSolicitado>(_resolverComunicado);
    on<ComunicadoEliminarSolicitado>(_eliminarComunicado);
    on<AlertaComunicadoOcultada>(_ocultarAlerta);
    on<MensajeComunicadosConsumido>(_consumirMensaje);
  }

  final ListarAlertasComunicadosUseCase _listarAlertas;
  final ListarNoticiasComunicadosUseCase _listarNoticias;
  final ListarHistorialComunicadosUseCase _listarHistorial;
  final CrearComunicadoUseCase _crear;
  final ResolverComunicadoUseCase _resolver;
  final EliminarComunicadoUseCase _eliminar;

  Future<void> _solicitar(
    ComunicadosSolicitados event,
    Emitter<ComunicadosState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ComunicadosStatus.cargando,
        esGestor: event.esGestor,
        vista: event.esGestor ? state.vista : VistaComunicados.tablero,
        limpiarMensaje: true,
      ),
    );
    await _cargar(emit);
  }

  Future<void> _refrescar(
    ComunicadosRefrescadas event,
    Emitter<ComunicadosState> emit,
  ) async {
    emit(state.copyWith(status: ComunicadosStatus.cargando, limpiarMensaje: true));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<ComunicadosState> emit) async {
    final alertas = await _listarAlertas();
    final noticias = await _listarNoticias();

    List<Comunicado> historial = state.historial;
    if (state.esGestor) {
      final resultado = await _listarHistorial();
      if (resultado.isLeft()) {
        emit(
          state.copyWith(
            status: ComunicadosStatus.error,
            mensaje: _mensajeDe(resultado),
          ),
        );
        return;
      }
      historial = resultado.getOrElse((_) => const []);
    }

    if (alertas.isLeft() || noticias.isLeft()) {
      emit(
        state.copyWith(
          status: ComunicadosStatus.error,
          mensaje: _mensajeDe(alertas.isLeft() ? alertas : noticias),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ComunicadosStatus.cargado,
        alertas: alertas.getOrElse((_) => const []),
        noticias: noticias.getOrElse((_) => const []),
        historial: historial,
        limpiarMensaje: true,
      ),
    );
  }

  void _cambiarVista(
    VistaComunicadosCambiada event,
    Emitter<ComunicadosState> emit,
  ) {
    emit(state.copyWith(vista: event.vista));
  }

  void _cambiarCategoria(
    CategoriaComunicadosCambiada event,
    Emitter<ComunicadosState> emit,
  ) {
    emit(state.copyWith(categoria: event.categoria));
  }

  Future<void> _crearComunicado(
    ComunicadoCreadoSolicitado event,
    Emitter<ComunicadosState> emit,
  ) async {
    emit(state.copyWith(creando: true, limpiarMensaje: true));
    final resultado = await _crear(
      tipo: event.tipo,
      titulo: event.titulo,
      mensaje: event.mensaje,
      categoria: event.categoria,
      destinatarios: event.destinatarios,
      adjunto: event.adjunto,
    );

    if (resultado.isLeft()) {
      emit(
        state.copyWith(
          creando: false,
          mensaje: _mensajeDe(resultado),
        ),
      );
      return;
    }

    final comunicado = resultado.getOrElse((_) => throw StateError(''));
    final alertas = comunicado.esAlerta
        ? [comunicado, ...state.alertas]
        : state.alertas;
    final noticias = comunicado.esNoticia
        ? [comunicado, ...state.noticias]
        : state.noticias;
    final historial = state.esGestor
        ? [comunicado, ...state.historial]
        : state.historial;

    emit(
      state.copyWith(
        creando: false,
        alertas: alertas,
        noticias: noticias,
        historial: historial,
        vista: VistaComunicados.tablero,
        mensaje: comunicado.esAlerta
            ? 'Alerta publicada y notificada.'
            : 'Noticia publicada y notificada.',
      ),
    );
  }

  Future<void> _resolverComunicado(
    ComunicadoResolverSolicitado event,
    Emitter<ComunicadosState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _resolver(event.id);

    if (resultado.isLeft()) {
      emit(
        state.copyWith(
          limpiarProcesando: true,
          mensaje: _mensajeDe(resultado),
        ),
      );
      return;
    }

    final comunicado = resultado.getOrElse((_) => throw StateError(''));
    emit(
      state.copyWith(
        alertas: state.alertas.where((item) => item.id != event.id).toList(),
        historial: _reemplazar(state.historial, comunicado),
        limpiarProcesando: true,
        mensaje: 'Alerta marcada como resuelta.',
      ),
    );
  }

  Future<void> _eliminarComunicado(
    ComunicadoEliminarSolicitado event,
    Emitter<ComunicadosState> emit,
  ) async {
    emit(state.copyWith(procesandoId: event.id, limpiarMensaje: true));
    final resultado = await _eliminar(event.id);

    if (resultado.isLeft()) {
      emit(
        state.copyWith(
          limpiarProcesando: true,
          mensaje: _mensajeDe(resultado),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        noticias: state.noticias.where((item) => item.id != event.id).toList(),
        historial: state.historial.where((item) => item.id != event.id).toList(),
        limpiarProcesando: true,
        mensaje: 'Comunicado eliminado.',
      ),
    );
  }

  void _ocultarAlerta(
    AlertaComunicadoOcultada event,
    Emitter<ComunicadosState> emit,
  ) {
    emit(state.copyWith(alertasOcultas: {...state.alertasOcultas, event.id}));
  }

  void _consumirMensaje(
    MensajeComunicadosConsumido event,
    Emitter<ComunicadosState> emit,
  ) {
    emit(state.copyWith(limpiarMensaje: true));
  }

  List<Comunicado> _reemplazar(
    List<Comunicado> comunicados,
    Comunicado actualizado,
  ) {
    return comunicados
        .map((item) => item.id == actualizado.id ? actualizado : item)
        .toList();
  }

  String _mensajeDe(Either<Failure, dynamic> resultado) {
    return resultado.fold(
      (failure) => failure.message,
      (_) => 'Ocurrió un error inesperado.',
    );
  }
}
