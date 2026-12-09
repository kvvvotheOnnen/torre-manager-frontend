import 'package:equatable/equatable.dart';

class PagoGastoComun extends Equatable {
  const PagoGastoComun({
    required this.id,
    required this.boletaId,
    required this.periodo,
    required this.periodoNombre,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.agrupacion,
    required this.usuario,
    required this.monto,
    required this.estado,
    required this.responseCode,
    required this.estadoTransbank,
    required this.authorizationCode,
    required this.paymentTypeCode,
    required this.installmentsNumber,
    required this.cardLast4,
    required this.transaccionEn,
    required this.pagadoEn,
    required this.creadoEn,
    this.incluyeMultas = false,
    this.montoMultas = 0,
  });

  final String id;
  final String boletaId;
  final String periodo;
  final String periodoNombre;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? agrupacion;
  final String? usuario;
  final int monto;
  final String estado;
  final int? responseCode;
  final String? estadoTransbank;
  final String? authorizationCode;
  final String? paymentTypeCode;
  final int? installmentsNumber;
  final String? cardLast4;
  final DateTime? transaccionEn;
  final DateTime? pagadoEn;
  final DateTime? creadoEn;
  final bool incluyeMultas;
  final int montoMultas;

  bool get aprobado => estado == 'aprobado';
  bool get rechazado => estado == 'rechazado';
  bool get cancelado => estado == 'cancelado';

  @override
  List<Object?> get props => [
    id,
    boletaId,
    periodo,
    periodoNombre,
    unidadPrincipalId,
    unidadIdentificador,
    agrupacion,
    usuario,
    monto,
    estado,
    responseCode,
    estadoTransbank,
    authorizationCode,
    paymentTypeCode,
    installmentsNumber,
    cardLast4,
    transaccionEn,
    pagadoEn,
    creadoEn,
    incluyeMultas,
    montoMultas,
  ];
}
