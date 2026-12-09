import 'package:equatable/equatable.dart';

import 'bloqueo_reserva.dart';
import 'reserva.dart';
import 'estado_dia.dart';

class EspacioReservable extends Equatable {
  const EspacioReservable({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.capacidad,
    required this.precioReferencia,
    required this.requiereAprobacion,
    required this.diasAnticipacion,
    required this.imagen,
    required this.atributos,
  });

  final String id;
  final String nombre;
  final String? descripcion;
  final int capacidad;
  final int precioReferencia;
  final bool requiereAprobacion;
  final int diasAnticipacion;
  final String? imagen;
  final Map<String, dynamic> atributos;

  @override
  List<Object?> get props => [
    id,
    nombre,
    descripcion,
    capacidad,
    precioReferencia,
    requiereAprobacion,
    diasAnticipacion,
    imagen,
    atributos,
  ];
}

class DiaCalendario extends Equatable {
  const DiaCalendario({
    required this.fecha,
    required this.estado,
    required this.esPropia,
    required this.reserva,
    this.bloqueo,
  });

  final DateTime fecha;
  final EstadoDia estado;
  final bool esPropia;
  final Reserva? reserva;
  final BloqueoReserva? bloqueo;

  bool get disponible => estado == EstadoDia.disponible;

  @override
  List<Object?> get props => [fecha, estado, esPropia, reserva, bloqueo];
}

class CalendarioEspacio extends Equatable {
  const CalendarioEspacio({
    required this.espacio,
    required this.anio,
    required this.mes,
    required this.dias,
  });

  final EspacioReservable espacio;
  final int anio;
  final int mes;
  final List<DiaCalendario> dias;

  @override
  List<Object?> get props => [espacio, anio, mes, dias];
}

class UnidadReservable extends Equatable {
  const UnidadReservable({required this.id, required this.identificador});

  final String id;
  final String identificador;

  @override
  List<Object?> get props => [id, identificador];
}

class TerminosReserva extends Equatable {
  const TerminosReserva({required this.version, required this.texto});

  final String version;
  final String texto;

  @override
  List<Object?> get props => [version, texto];
}
