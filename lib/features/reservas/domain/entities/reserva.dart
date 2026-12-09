import 'package:equatable/equatable.dart';

/// Estado de una reserva según el backend.
enum EstadoReserva {
  pendiente,
  aprobada,
  rechazada,
  cancelada,
  expirada;

  static EstadoReserva desde(String valor) {
    return switch (valor) {
      'aprobada' => EstadoReserva.aprobada,
      'rechazada' => EstadoReserva.rechazada,
      'cancelada' => EstadoReserva.cancelada,
      'expirada' => EstadoReserva.expirada,
      _ => EstadoReserva.pendiente,
    };
  }

  String get valor => name;

  String get etiqueta {
    return switch (this) {
      EstadoReserva.pendiente => 'Pendiente de aprobación',
      EstadoReserva.aprobada => 'Aprobada',
      EstadoReserva.rechazada => 'Rechazada',
      EstadoReserva.cancelada => 'Cancelada',
      EstadoReserva.expirada => 'Expirada por falta de pago',
    };
  }

  bool get estaActiva =>
      this == EstadoReserva.pendiente || this == EstadoReserva.aprobada;

  bool get esFinal => !estaActiva;
}

/// Estado del pago asociado a una reserva aprobada con cobro.
enum EstadoPagoReserva {
  pendiente,
  aprobado,
  rechazado,
  expirado;

  static EstadoPagoReserva? desde(String? valor) {
    return switch (valor) {
      'pendiente' => EstadoPagoReserva.pendiente,
      'aprobado' => EstadoPagoReserva.aprobado,
      'rechazado' => EstadoPagoReserva.rechazado,
      'expirado' => EstadoPagoReserva.expirado,
      _ => null,
    };
  }

  String get valor => name;

  String get etiqueta {
    return switch (this) {
      EstadoPagoReserva.pendiente => 'Pago pendiente',
      EstadoPagoReserva.aprobado => 'Pagado',
      EstadoPagoReserva.rechazado => 'Pago rechazado',
      EstadoPagoReserva.expirado => 'Pago expirado',
    };
  }

  bool get permitePago =>
      this == EstadoPagoReserva.pendiente || this == EstadoPagoReserva.rechazado;
}

class Reserva extends Equatable {
  const Reserva({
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

  @override
  List<Object?> get props => [
    id,
    proyectoId,
    espacioId,
    espacioNombre,
    unidadPrincipalId,
    unidadIdentificador,
    usuarioId,
    solicitanteNombre,
    fecha,
    cantidadPersonas,
    motivo,
    nombreResponsable,
    estado,
    estadoEtiqueta,
    monto,
    estadoPago,
    estadoPagoEtiqueta,
    pagoExpiraEn,
    pagadoEn,
    precioReferencia,
    motivoRechazo,
    decididoPorNombre,
    decididoEn,
    creadoEn,
    esPropia,
    puedeCancelar,
    puedePagar,
  ];
}
