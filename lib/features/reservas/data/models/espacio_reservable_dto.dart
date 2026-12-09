import '../../domain/entities/bloqueo_reserva.dart';
import '../../domain/entities/espacio_reservable.dart';
import '../../domain/entities/estado_dia.dart';
import '../../domain/entities/reserva.dart';
import 'bloqueo_reserva_dto.dart';
import 'reserva_dto.dart';
import 'reservas_dto_utils.dart';

class EspacioReservableDto {
  const EspacioReservableDto({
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

  factory EspacioReservableDto.fromJson(Map<String, dynamic> json) {
    return EspacioReservableDto(
      id: textoRequerido(json['id']),
      nombre: textoRequerido(json['nombre']),
      descripcion: textoOpcional(json['descripcion']),
      capacidad: entero(json['capacidad']),
      precioReferencia: entero(json['precio_referencia']),
      requiereAprobacion: booleano(json['requiere_aprobacion']),
      diasAnticipacion: entero(json['dias_anticipacion']),
      imagen: textoOpcional(json['imagen']),
      atributos: mapa(json['atributos']),
    );
  }

  final String id;
  final String nombre;
  final String? descripcion;
  final int capacidad;
  final int precioReferencia;
  final bool requiereAprobacion;
  final int diasAnticipacion;
  final String? imagen;
  final Map<String, dynamic> atributos;

  EspacioReservable toEntity() {
    return EspacioReservable(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      capacidad: capacidad,
      precioReferencia: precioReferencia,
      requiereAprobacion: requiereAprobacion,
      diasAnticipacion: diasAnticipacion,
      imagen: imagen,
      atributos: atributos,
    );
  }
}

class DiaCalendarioDto {
  const DiaCalendarioDto({
    required this.fecha,
    required this.estado,
    required this.esPropia,
    required this.reserva,
    this.bloqueo,
  });

  factory DiaCalendarioDto.fromJson(Map<String, dynamic> json) {
    final reserva = json['reserva'];
    final bloqueo = json['bloqueo'];
    return DiaCalendarioDto(
      fecha: fechaRequerida(json['fecha']),
      estado: EstadoDia.desde(textoRequerido(json['estado'])),
      esPropia: booleano(json['es_propia']),
      reserva: reserva is Map
          ? ReservaDto.fromJson(Map<String, dynamic>.from(reserva)).toEntity()
          : null,
      bloqueo: bloqueo is Map
          ? BloqueoReservaDto.fromJson(
              Map<String, dynamic>.from(bloqueo),
            ).toEntity()
          : null,
    );
  }

  final DateTime fecha;
  final EstadoDia estado;
  final bool esPropia;
  final Reserva? reserva;
  final BloqueoReserva? bloqueo;

  DiaCalendario toEntity() {
    return DiaCalendario(
      fecha: fecha,
      estado: estado,
      esPropia: esPropia,
      reserva: reserva,
      bloqueo: bloqueo,
    );
  }
}

class CalendarioEspacioDto {
  const CalendarioEspacioDto({
    required this.espacio,
    required this.anio,
    required this.mes,
    required this.dias,
  });

  factory CalendarioEspacioDto.fromJson(Map<String, dynamic> json) {
    final espacio = json['espacio'];
    if (espacio is! Map) {
      throw const FormatException('Respuesta inesperada del servidor.');
    }

    final dias = json['dias'] as List<dynamic>? ?? const [];

    return CalendarioEspacioDto(
      espacio: EspacioReservableDto.fromJson(
        Map<String, dynamic>.from(espacio),
      ),
      anio: entero(json['anio']),
      mes: entero(json['mes']),
      dias: dias
          .whereType<Map>()
          .map(
            (dia) => DiaCalendarioDto.fromJson(Map<String, dynamic>.from(dia)),
          )
          .toList(growable: false),
    );
  }

  final EspacioReservableDto espacio;
  final int anio;
  final int mes;
  final List<DiaCalendarioDto> dias;

  CalendarioEspacio toEntity() {
    return CalendarioEspacio(
      espacio: espacio.toEntity(),
      anio: anio,
      mes: mes,
      dias: dias.map((dia) => dia.toEntity()).toList(growable: false),
    );
  }
}

class UnidadReservableDto {
  const UnidadReservableDto({required this.id, required this.identificador});

  factory UnidadReservableDto.fromJson(Map<String, dynamic> json) {
    return UnidadReservableDto(
      id: textoRequerido(json['id']),
      identificador: textoRequerido(json['identificador']),
    );
  }

  final String id;
  final String identificador;

  UnidadReservable toEntity() {
    return UnidadReservable(id: id, identificador: identificador);
  }
}

class TerminosReservaDto {
  const TerminosReservaDto({required this.version, required this.texto});

  factory TerminosReservaDto.fromJson(Map<String, dynamic> json) {
    return TerminosReservaDto(
      version: textoRequerido(json['version']),
      texto: textoRequerido(json['texto']),
    );
  }

  final String version;
  final String texto;

  TerminosReserva toEntity() {
    return TerminosReserva(version: version, texto: texto);
  }
}
