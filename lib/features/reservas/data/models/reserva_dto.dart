import '../../domain/entities/reserva.dart';
import 'reservas_dto_utils.dart';

class ReservaDto {
  const ReservaDto({
    required this.id,
    required this.proyectoId,
    required this.espacioId,
    required this.espacioNombre,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.usuarioId,
    required this.solicitanteNombre,
    required this.fecha,
    required this.cantidadPersonas,
    required this.motivo,
    required this.nombreResponsable,
    required this.estado,
    required this.estadoEtiqueta,
    required this.motivoRechazo,
    required this.decididoPorNombre,
    required this.decididoEn,
    required this.creadoEn,
    required this.esPropia,
    required this.puedeCancelar,
  });

  factory ReservaDto.fromJson(Map<String, dynamic> json) {
    final estado = EstadoReserva.desde(textoRequerido(json['estado']));
    return ReservaDto(
      id: textoRequerido(json['id']),
      proyectoId: textoRequerido(json['proyecto_id']),
      espacioId: textoRequerido(json['espacio_id']),
      espacioNombre: textoRequerido(json['espacio_nombre']),
      unidadPrincipalId: textoRequerido(json['unidad_principal_id']),
      unidadIdentificador: textoRequerido(json['unidad_identificador']),
      usuarioId: textoRequerido(json['usuario_id']),
      solicitanteNombre: textoRequerido(json['solicitante_nombre']),
      fecha: fechaRequerida(json['fecha']),
      cantidadPersonas: entero(json['cantidad_personas']),
      motivo: textoRequerido(json['motivo']),
      nombreResponsable: textoRequerido(json['nombre_responsable']),
      estado: estado,
      estadoEtiqueta:
          textoOpcional(json['estado_etiqueta']) ?? estado.etiqueta,
      motivoRechazo: textoOpcional(json['motivo_rechazo']),
      decididoPorNombre: textoOpcional(json['decidido_por_nombre']),
      decididoEn: fechaOpcional(json['decidido_en']),
      creadoEn: fechaOpcional(json['creado_en']),
      esPropia: booleano(json['es_propia']),
      puedeCancelar: booleano(json['puede_cancelar']),
    );
  }

  final String id;
  final String proyectoId;
  final String espacioId;
  final String espacioNombre;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String usuarioId;
  final String solicitanteNombre;
  final DateTime fecha;
  final int cantidadPersonas;
  final String motivo;
  final String nombreResponsable;
  final EstadoReserva estado;
  final String estadoEtiqueta;
  final String? motivoRechazo;
  final String? decididoPorNombre;
  final DateTime? decididoEn;
  final DateTime? creadoEn;
  final bool esPropia;
  final bool puedeCancelar;

  Reserva toEntity() {
    return Reserva(
      id: id,
      proyectoId: proyectoId,
      espacioId: espacioId,
      espacioNombre: espacioNombre,
      unidadPrincipalId: unidadPrincipalId,
      unidadIdentificador: unidadIdentificador,
      usuarioId: usuarioId,
      solicitanteNombre: solicitanteNombre,
      fecha: fecha,
      cantidadPersonas: cantidadPersonas,
      motivo: motivo,
      nombreResponsable: nombreResponsable,
      estado: estado,
      estadoEtiqueta: estadoEtiqueta,
      motivoRechazo: motivoRechazo,
      decididoPorNombre: decididoPorNombre,
      decididoEn: decididoEn,
      creadoEn: creadoEn,
      esPropia: esPropia,
      puedeCancelar: puedeCancelar,
    );
  }
}
