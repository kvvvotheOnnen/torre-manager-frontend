// El constructor expone nombres legibles y asigna a campos privados.
// ignore_for_file: prefer_initializing_formals

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/acceso.dart';
import '../../domain/entities/configuracion_control_acceso.dart';
import '../../domain/entities/estacionamiento.dart';
import '../../domain/entities/unidad_con_ocupantes.dart';
import '../../domain/entities/unidad_disponible.dart';
import '../../domain/entities/visita.dart';
import '../../domain/usecases/actualizar_configuracion_usecase.dart';
import '../../domain/usecases/cancelar_visita_usecase.dart';
import '../../domain/usecases/crear_visita_usecase.dart';
import '../../domain/usecases/listar_bitacora_usecase.dart';
import '../../domain/usecases/listar_estacionamientos_usecase.dart';
import '../../domain/usecases/listar_mis_unidades_usecase.dart';
import '../../domain/usecases/listar_mis_visitas_usecase.dart';
import '../../domain/usecases/listar_unidades_control_acceso_usecase.dart';
import '../../domain/usecases/listar_visitas_esperadas_usecase.dart';
import '../../domain/usecases/listar_visitas_pasadas_usecase.dart';
import '../../domain/usecases/obtener_configuracion_usecase.dart';
import '../../domain/usecases/registrar_acceso_usecase.dart';
import '../../domain/usecases/registrar_salida_usecase.dart';

enum ControlAccesoStatus { inicial, cargando, cargado, error }

sealed class ControlAccesoEvent {
  const ControlAccesoEvent();
}

final class ControlAccesoIniciado extends ControlAccesoEvent {
  const ControlAccesoIniciado({
    required this.puedeMisVisitas,
    required this.puedeBitacora,
    required this.puedeRegistrar,
    required this.puedeConfigurar,
  });

  final bool puedeMisVisitas;
  final bool puedeBitacora;
  final bool puedeRegistrar;
  final bool puedeConfigurar;
}

final class ControlAccesoRefrescado extends ControlAccesoEvent {
  const ControlAccesoRefrescado();
}

final class VisitaCreadaSolicitada extends ControlAccesoEvent {
  const VisitaCreadaSolicitada({
    required this.unidadPrincipalId,
    required this.nombreVisitante,
    required this.documento,
    required this.telefono,
    required this.cantidadPersonas,
    required this.fecha,
    required this.horaDesde,
    required this.horaHasta,
    required this.requiereEstacionamiento,
    required this.patente,
    required this.notas,
  });

  final String unidadPrincipalId;
  final String nombreVisitante;
  final String? documento;
  final String? telefono;
  final int cantidadPersonas;
  final DateTime fecha;
  final String horaDesde;
  final String horaHasta;
  final bool requiereEstacionamiento;
  final String? patente;
  final String? notas;
}

final class VisitaCancelarSolicitada extends ControlAccesoEvent {
  const VisitaCancelarSolicitada(this.id);

  final String id;
}

final class AccesoRegistrarSolicitado extends ControlAccesoEvent {
  const AccesoRegistrarSolicitado({
    required this.tipoPersona,
    required this.nombre,
    this.visitaId,
    this.unidadPrincipalId,
    this.usuarioResidenteId,
    this.documento,
    this.patente,
    required this.usarEstacionamiento,
    this.estacionamientoId,
    this.observaciones,
  });

  final String tipoPersona;
  final String? visitaId;
  final String? unidadPrincipalId;
  final String? usuarioResidenteId;
  final String nombre;
  final String? documento;
  final String? patente;
  final bool usarEstacionamiento;
  final String? estacionamientoId;
  final String? observaciones;
}

final class SalidaRegistrarSolicitada extends ControlAccesoEvent {
  const SalidaRegistrarSolicitada({
    required this.id,
    required this.cerrarVehiculo,
  });

  final String id;
  final bool cerrarVehiculo;
}

final class BitacoraFiltroCambiado extends ControlAccesoEvent {
  const BitacoraFiltroCambiado({
    this.fecha,
    this.tipoPersona,
    this.soloAbiertos,
  });

  final String? fecha;
  final String? tipoPersona;
  final bool? soloAbiertos;
}

final class ConfiguracionActualizarSolicitada extends ControlAccesoEvent {
  const ConfiguracionActualizarSolicitada({
    required this.horaLimite,
    required this.minutosTolerancia,
  });

  final String horaLimite;
  final int minutosTolerancia;
}

final class MensajeControlAccesoConsumido extends ControlAccesoEvent {
  const MensajeControlAccesoConsumido();
}

class ControlAccesoState extends Equatable {
  const ControlAccesoState({
    this.status = ControlAccesoStatus.inicial,
    this.misVisitas = const [],
    this.misUnidades = const [],
    this.visitasEsperadas = const [],
    this.visitasPasadas = const [],
    this.unidades = const [],
    this.accesos = const [],
    this.estacionamientos = const [],
    this.configuracion,
    this.mensaje,
    this.puedeMisVisitas = false,
    this.puedeBitacora = false,
    this.puedeRegistrar = false,
    this.puedeConfigurar = false,
    this.procesando = false,
    this.filtroFecha,
    this.filtroTipoPersona,
    this.soloAbiertos = false,
  });

  final ControlAccesoStatus status;
  final List<Visita> misVisitas;
  final List<UnidadDisponible> misUnidades;
  final List<Visita> visitasEsperadas;
  final List<Visita> visitasPasadas;
  final List<UnidadConOcupantes> unidades;
  final List<Acceso> accesos;
  final List<Estacionamiento> estacionamientos;
  final ConfiguracionControlAcceso? configuracion;
  final String? mensaje;
  final bool puedeMisVisitas;
  final bool puedeBitacora;
  final bool puedeRegistrar;
  final bool puedeConfigurar;
  final bool procesando;
  final String? filtroFecha;
  final String? filtroTipoPersona;
  final bool soloAbiertos;

  bool get cargando => status == ControlAccesoStatus.cargando;
  bool get tieneError => status == ControlAccesoStatus.error;
  bool get tieneAcceso => puedeMisVisitas || puedeBitacora;

  List<Estacionamiento> get estacionamientosVisita =>
      estacionamientos.where((e) => e.esVisita).toList(growable: false);

  List<Acceso> get accesosAbiertos =>
      accesos.where((a) => a.estaDentro).toList(growable: false);

  ControlAccesoState copyWith({
    ControlAccesoStatus? status,
    List<Visita>? misVisitas,
    List<UnidadDisponible>? misUnidades,
    List<Visita>? visitasEsperadas,
    List<Visita>? visitasPasadas,
    List<UnidadConOcupantes>? unidades,
    List<Acceso>? accesos,
    List<Estacionamiento>? estacionamientos,
    ConfiguracionControlAcceso? configuracion,
    String? mensaje,
    bool limpiarMensaje = false,
    bool? puedeMisVisitas,
    bool? puedeBitacora,
    bool? puedeRegistrar,
    bool? puedeConfigurar,
    bool? procesando,
    String? filtroFecha,
    bool limpiarFiltroFecha = false,
    String? filtroTipoPersona,
    bool limpiarFiltroTipoPersona = false,
    bool? soloAbiertos,
  }) {
    return ControlAccesoState(
      status: status ?? this.status,
      misVisitas: misVisitas ?? this.misVisitas,
      misUnidades: misUnidades ?? this.misUnidades,
      visitasEsperadas: visitasEsperadas ?? this.visitasEsperadas,
      visitasPasadas: visitasPasadas ?? this.visitasPasadas,
      unidades: unidades ?? this.unidades,
      accesos: accesos ?? this.accesos,
      estacionamientos: estacionamientos ?? this.estacionamientos,
      configuracion: configuracion ?? this.configuracion,
      mensaje: limpiarMensaje ? null : (mensaje ?? this.mensaje),
      puedeMisVisitas: puedeMisVisitas ?? this.puedeMisVisitas,
      puedeBitacora: puedeBitacora ?? this.puedeBitacora,
      puedeRegistrar: puedeRegistrar ?? this.puedeRegistrar,
      puedeConfigurar: puedeConfigurar ?? this.puedeConfigurar,
      procesando: procesando ?? this.procesando,
      filtroFecha: limpiarFiltroFecha
          ? null
          : (filtroFecha ?? this.filtroFecha),
      filtroTipoPersona: limpiarFiltroTipoPersona
          ? null
          : (filtroTipoPersona ?? this.filtroTipoPersona),
      soloAbiertos: soloAbiertos ?? this.soloAbiertos,
    );
  }

  @override
  List<Object?> get props => [
    status,
    misVisitas,
    misUnidades,
    visitasEsperadas,
    visitasPasadas,
    unidades,
    accesos,
    estacionamientos,
    configuracion,
    mensaje,
    puedeMisVisitas,
    puedeBitacora,
    puedeRegistrar,
    puedeConfigurar,
    procesando,
    filtroFecha,
    filtroTipoPersona,
    soloAbiertos,
  ];
}

class ControlAccesoBloc
    extends Bloc<ControlAccesoEvent, ControlAccesoState> {
  ControlAccesoBloc({
    required ListarMisVisitasUseCase listarMisVisitas,
    required CrearVisitaUseCase crearVisita,
    required CancelarVisitaUseCase cancelarVisita,
    required ListarMisUnidadesUseCase listarMisUnidades,
    required ListarVisitasEsperadasUseCase listarVisitasEsperadas,
    required ListarVisitasPasadasUseCase listarVisitasPasadas,
    required ListarUnidadesControlAccesoUseCase listarUnidades,
    required ListarBitacoraUseCase listarBitacora,
    required ListarEstacionamientosUseCase listarEstacionamientos,
    required RegistrarAccesoUseCase registrarAcceso,
    required RegistrarSalidaUseCase registrarSalida,
    required ObtenerConfiguracionUseCase obtenerConfiguracion,
    required ActualizarConfiguracionUseCase actualizarConfiguracion,
  }) : _listarMisVisitas = listarMisVisitas,
       _crearVisita = crearVisita,
       _cancelarVisita = cancelarVisita,
       _listarMisUnidades = listarMisUnidades,
       _listarVisitasEsperadas = listarVisitasEsperadas,
       _listarVisitasPasadas = listarVisitasPasadas,
       _listarUnidades = listarUnidades,
       _listarBitacora = listarBitacora,
       _listarEstacionamientos = listarEstacionamientos,
       _registrarAcceso = registrarAcceso,
       _registrarSalida = registrarSalida,
       _obtenerConfiguracion = obtenerConfiguracion,
       _actualizarConfiguracion = actualizarConfiguracion,
       super(const ControlAccesoState()) {
    on<ControlAccesoIniciado>(_iniciar);
    on<ControlAccesoRefrescado>(_refrescar);
    on<VisitaCreadaSolicitada>(_crear);
    on<VisitaCancelarSolicitada>(_cancelar);
    on<AccesoRegistrarSolicitado>(_registrar);
    on<SalidaRegistrarSolicitada>(_salida);
    on<BitacoraFiltroCambiado>(_cambiarFiltro);
    on<ConfiguracionActualizarSolicitada>(_actualizarConfig);
    on<MensajeControlAccesoConsumido>(
      (event, emit) => emit(state.copyWith(limpiarMensaje: true)),
    );
  }

  final ListarMisVisitasUseCase _listarMisVisitas;
  final CrearVisitaUseCase _crearVisita;
  final CancelarVisitaUseCase _cancelarVisita;
  final ListarMisUnidadesUseCase _listarMisUnidades;
  final ListarVisitasEsperadasUseCase _listarVisitasEsperadas;
  final ListarVisitasPasadasUseCase _listarVisitasPasadas;
  final ListarUnidadesControlAccesoUseCase _listarUnidades;
  final ListarBitacoraUseCase _listarBitacora;
  final ListarEstacionamientosUseCase _listarEstacionamientos;
  final RegistrarAccesoUseCase _registrarAcceso;
  final RegistrarSalidaUseCase _registrarSalida;
  final ObtenerConfiguracionUseCase _obtenerConfiguracion;
  final ActualizarConfiguracionUseCase _actualizarConfiguracion;

  Future<void> _iniciar(
    ControlAccesoIniciado event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ControlAccesoStatus.cargando,
        puedeMisVisitas: event.puedeMisVisitas,
        puedeBitacora: event.puedeBitacora,
        puedeRegistrar: event.puedeRegistrar,
        puedeConfigurar: event.puedeConfigurar,
        limpiarMensaje: true,
      ),
    );
    await _cargar(emit);
  }

  Future<void> _refrescar(
    ControlAccesoRefrescado event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(status: ControlAccesoStatus.cargando));
    await _cargar(emit);
  }

  Future<void> _cargar(Emitter<ControlAccesoState> emit) async {
    String? error;

    if (state.puedeMisVisitas) {
      final visitas = await _listarMisVisitas();
      final unidades = await _listarMisUnidades();
      visitas.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(misVisitas: resultado));
      });
      unidades.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(misUnidades: resultado));
      });
    }

    if (state.puedeBitacora) {
      final esperadas = await _listarVisitasEsperadas();
      final pasadas = await _listarVisitasPasadas();
      final unidades = await _listarUnidades();
      final accesos = await _listarBitacora(
        fecha: state.filtroFecha,
        tipoPersona: state.filtroTipoPersona,
        soloAbiertos: state.soloAbiertos ? true : null,
      );
      final estacionamientos = await _listarEstacionamientos();

      esperadas.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(visitasEsperadas: resultado));
      });
      pasadas.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(visitasPasadas: resultado));
      });
      unidades.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(unidades: resultado));
      });
      accesos.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(accesos: resultado));
      });
      estacionamientos.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(estacionamientos: resultado));
      });
    }

    if (state.puedeConfigurar) {
      final configuracion = await _obtenerConfiguracion();
      configuracion.fold((failure) => error ??= failure.message, (resultado) {
        emit(state.copyWith(configuracion: resultado));
      });
    }

    emit(
      state.copyWith(
        status: error == null ? ControlAccesoStatus.cargado : ControlAccesoStatus.error,
        mensaje: error,
      ),
    );
  }

  Future<void> _crear(
    VisitaCreadaSolicitada event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));
    final resultado = await _crearVisita(
      unidadPrincipalId: event.unidadPrincipalId,
      nombreVisitante: event.nombreVisitante,
      documento: event.documento,
      telefono: event.telefono,
      cantidadPersonas: event.cantidadPersonas,
      fecha: event.fecha,
      horaDesde: event.horaDesde,
      horaHasta: event.horaHasta,
      requiereEstacionamiento: event.requiereEstacionamiento,
      patente: event.patente,
      notas: event.notas,
    );

    final visita = resultado.fold<Visita?>(
      (failure) {
        emit(state.copyWith(procesando: false, mensaje: failure.message));
        return null;
      },
      (visita) => visita,
    );

    if (visita == null) return;

    emit(
      state.copyWith(
        procesando: false,
        misVisitas: [
          visita,
          ...state.misVisitas.where((item) => item.id != visita.id),
        ],
        mensaje: 'Visita registrada.',
      ),
    );
    await _refrescarGestion(emit);
  }

  Future<void> _cancelar(
    VisitaCancelarSolicitada event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));
    final resultado = await _cancelarVisita(event.id);
    resultado.fold(
      (failure) => emit(
        state.copyWith(procesando: false, mensaje: failure.message),
      ),
      (visita) {
        emit(
          state.copyWith(
            procesando: false,
            misVisitas: _reemplazarVisita(state.misVisitas, visita),
            visitasEsperadas: _reemplazarVisita(
              state.visitasEsperadas,
              visita,
            ),
            visitasPasadas: state.puedeBitacora
                ? _reemplazarVisita(state.visitasPasadas, visita)
                : state.visitasPasadas,
            mensaje: 'Visita cancelada.',
          ),
        );
      },
    );
  }

  Future<void> _registrar(
    AccesoRegistrarSolicitado event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));
    final resultado = await _registrarAcceso(
      tipoPersona: event.tipoPersona,
      visitaId: event.visitaId,
      unidadPrincipalId: event.unidadPrincipalId,
      usuarioResidenteId: event.usuarioResidenteId,
      nombre: event.nombre,
      documento: event.documento,
      patente: event.patente,
      usarEstacionamiento: event.usarEstacionamiento,
      estacionamientoId: event.estacionamientoId,
      observaciones: event.observaciones,
    );

    final acceso = resultado.fold<Acceso?>(
      (failure) {
        emit(state.copyWith(procesando: false, mensaje: failure.message));
        return null;
      },
      (acceso) => acceso,
    );

    if (acceso == null) return;

    emit(
      state.copyWith(
        procesando: false,
        mensaje: 'Entrada registrada para ${acceso.nombre}.',
      ),
    );
    await _refrescarGestion(emit);
  }

  Future<void> _salida(
    SalidaRegistrarSolicitada event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));
    final resultado = await _registrarSalida(
      id: event.id,
      cerrarVehiculo: event.cerrarVehiculo,
    );

    final salida = resultado.fold<Acceso?>(
      (failure) {
        emit(state.copyWith(procesando: false, mensaje: failure.message));
        return null;
      },
      (salida) => salida,
    );

    if (salida == null) return;

    emit(
      state.copyWith(
        procesando: false,
        mensaje: 'Salida registrada para ${salida.nombre}.',
      ),
    );
    await _refrescarGestion(emit);
  }

  Future<void> _cambiarFiltro(
    BitacoraFiltroCambiado event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(
      state.copyWith(
        filtroFecha: event.fecha,
        limpiarFiltroFecha: event.fecha == null,
        filtroTipoPersona: event.tipoPersona,
        limpiarFiltroTipoPersona: event.tipoPersona == null,
        soloAbiertos: event.soloAbiertos ?? false,
      ),
    );

    if (!state.puedeBitacora) return;

    final resultado = await _listarBitacora(
      fecha: state.filtroFecha,
      tipoPersona: state.filtroTipoPersona,
      soloAbiertos: state.soloAbiertos ? true : null,
    );
    resultado.fold(
      (failure) => emit(state.copyWith(mensaje: failure.message)),
      (accesos) => emit(state.copyWith(accesos: accesos)),
    );
  }

  Future<void> _actualizarConfig(
    ConfiguracionActualizarSolicitada event,
    Emitter<ControlAccesoState> emit,
  ) async {
    emit(state.copyWith(procesando: true, limpiarMensaje: true));
    final resultado = await _actualizarConfiguracion(
      horaLimite: event.horaLimite,
      minutosTolerancia: event.minutosTolerancia,
    );
    resultado.fold(
      (failure) => emit(
        state.copyWith(procesando: false, mensaje: failure.message),
      ),
      (configuracion) => emit(
        state.copyWith(
          procesando: false,
          configuracion: configuracion,
          mensaje: 'Configuración actualizada.',
        ),
      ),
    );
  }

  Future<void> _refrescarGestion(Emitter<ControlAccesoState> emit) async {
    if (state.puedeMisVisitas) {
      final visitas = await _listarMisVisitas();
      visitas.fold((_) {}, (resultado) {
        emit(state.copyWith(misVisitas: resultado));
      });
    }

    if (!state.puedeBitacora) return;

    final esperadas = await _listarVisitasEsperadas();
    final pasadas = await _listarVisitasPasadas();
    final accesos = await _listarBitacora(
      fecha: state.filtroFecha,
      tipoPersona: state.filtroTipoPersona,
      soloAbiertos: state.soloAbiertos ? true : null,
    );
    final estacionamientos = await _listarEstacionamientos();

    esperadas.fold((_) {}, (resultado) {
      emit(state.copyWith(visitasEsperadas: resultado));
    });
    pasadas.fold((_) {}, (resultado) {
      emit(state.copyWith(visitasPasadas: resultado));
    });
    accesos.fold((_) {}, (resultado) {
      emit(state.copyWith(accesos: resultado));
    });
    estacionamientos.fold((_) {}, (resultado) {
      emit(state.copyWith(estacionamientos: resultado));
    });
  }

  List<Visita> _reemplazarVisita(List<Visita> visitas, Visita actualizada) {
    final existe = visitas.any((visita) => visita.id == actualizada.id);
    if (!existe) return [actualizada, ...visitas];
    return visitas
        .map((visita) => visita.id == actualizada.id ? actualizada : visita)
        .toList(growable: false);
  }
}
