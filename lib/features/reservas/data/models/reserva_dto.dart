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
    required this.monto,
    required this.estadoPago,
    required this.estadoPagoEtiqueta,
    required this.pagoExpiraEn,
    required this.pagadoEn,
    required this.precioReferencia,
    required this.motivoRechazo,
    required this.decididoPorNombre,
    required this.decididoEn,
    required this.creadoEn,
    required this.esPropia,
    required this.puedeCancelar,
    required this.puedePagar,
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
      monto: json['monto'] == null ? null : entero(json['monto']),
      estadoPago: EstadoPagoReserva.desde(textoOpcional(json['estado_pago'])),
      estadoPagoEtiqueta: textoOpcional(json['estado_pago_etiqueta']),
      pagoExpiraEn: fechaOpcional(json['pago_expira_en']),
      pagadoEn: fechaOpcional(json['pagado_en']),
      precioReferencia: json['precio_referencia'] == null
          ? null
          : entero(json['precio_referencia']),
      motivoRechazo: textoOpcional(json['motivo_rechazo']),
      decididoPorNombre: textoOpcional(json['decidido_por_nombre']),
      decididoEn: fechaOpcional(json['decidido_en']),
      creadoEn: fechaOpcional(json['creado_en']),
      esPropia: booleano(json['es_propia']),
      puedeCancelar: booleano(json['puede_cancelar']),
      puedePagar: booleano(json['puede_pagar']),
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
  final int? monto;
  final EstadoPagoReserva? estadoPago;
  final String? estadoPagoEtiqueta;
  final DateTime? pagoExpiraEn;
  final DateTime? pagadoEn;
  final int? precioReferencia;
  final String? motivoRechazo;
  final String? decididoPorNombre;
  final DateTime? decididoEn;
  final DateTime? creadoEn;
  final bool esPropia;
  final bool puedeCancelar;
  final bool puedePagar;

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
      monto: monto,
      estadoPago: estadoPago,
      estadoPagoEtiqueta: estadoPagoEtiqueta,
      pagoExpiraEn: pagoExpiraEn,
      pagadoEn: pagadoEn,
      precioReferencia: precioReferencia,
      motivoRechazo: motivoRechazo,
      decididoPorNombre: decididoPorNombre,
      decididoEn: decididoEn,
      creadoEn: creadoEn,
      esPropia: esPropia,
      puedeCancelar: puedeCancelar,
      puedePagar: puedePagar,
    );
  }
}
