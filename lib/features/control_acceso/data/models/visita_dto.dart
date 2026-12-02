import '../../domain/entities/estado_visita.dart';
import '../../domain/entities/visita.dart';
import 'control_acceso_dto_utils.dart';

class VisitaDto {
  const VisitaDto({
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

  factory VisitaDto.fromJson(Map<String, dynamic> json) {
    final estado = EstadoVisita.desde(texto(json['estado']));
    return VisitaDto(
      id: texto(json['id']),
      proyectoId: texto(json['proyecto_id']),
      unidadPrincipalId: texto(json['unidad_principal_id']),
      unidadIdentificador: texto(json['unidad_identificador']),
      usuarioId: textoOpcional(json['usuario_id']),
      usuarioNombre: textoOpcional(json['usuario_nombre']),
      origen: texto(json['origen']),
      nombreVisitante: texto(json['nombre_visitante']),
      documento: textoOpcional(json['documento']),
      telefono: textoOpcional(json['telefono']),
      cantidadPersonas: entero(json['cantidad_personas']),
      fecha: fechaRequerida(json['fecha']),
      horaDesde: texto(json['hora_desde']),
      horaHasta: texto(json['hora_hasta']),
      requiereEstacionamiento: booleano(json['requiere_estacionamiento']),
      patente: textoOpcional(json['patente']),
      notas: textoOpcional(json['notas']),
      estado: estado,
      estadoEtiqueta: textoOpcional(json['estado_etiqueta']) ?? estado.etiqueta,
      esPropia: booleano(json['es_propia']),
      puedeCancelar: booleano(json['puede_cancelar']),
      creadoEn: fechaOpcional(json['creado_en']),
    );
  }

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

  Visita toEntity() {
    return Visita(
      id: id,
      proyectoId: proyectoId,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      usuarioId: usuarioId,
      usuarioNombre: usuarioNombre,
      origen: origen,
      nombreVisitante: nombreVisitante,
      documento: documento,
      telefono: telefono,
      cantidadPersonas: cantidadPersonas,
      fecha: fecha,
      horaDesde: horaDesde,
      horaHasta: horaHasta,
      requiereEstacionamiento: requiereEstacionamiento,
      patente: patente,
      notas: notas,
      estado: estado,
      estadoEtiqueta: estadoEtiqueta,
      esPropia: esPropia,
      puedeCancelar: puedeCancelar,
      creadoEn: creadoEn,
    );
  }
}
