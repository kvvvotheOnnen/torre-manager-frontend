import 'package:equatable/equatable.dart';

enum TipoReportePagos { diario, mensual }

/// PDF de pagos de gasto común guardado automáticamente en el servidor.
class ReportePagosGuardado extends Equatable {
  const ReportePagosGuardado({
    required this.tipo,
    required this.clave,
    this.tamano,
    this.generadoEn,
  });

  final TipoReportePagos tipo;

  /// `AAAA-MM` en los mensuales, `AAAA-MM-DD` en los diarios.
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  @override
  List<Object?> get props => [tipo, clave, tamano, generadoEn];
}
