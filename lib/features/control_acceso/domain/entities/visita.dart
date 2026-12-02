import 'estado_visita.dart';

class Visita {
  const Visita({
    required this.id,
    required this.proyectoId,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.usuarioId,
    required this.usuarioNombre,
    required this.origen,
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
    required this.estado,
    required this.estadoEtiqueta,
    required this.esPropia,
    required this.puedeCancelar,
    required this.creadoEn,
  });

  final String id;
  final String proyectoId;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? usuarioId;
  final String? usuarioNombre;
  final String origen;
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
  final EstadoVisita estado;
  final String estadoEtiqueta;
  final bool esPropia;
  final bool puedeCancelar;
  final DateTime? creadoEn;

  String get rangoHorario => '$horaDesde - $horaHasta';
}
