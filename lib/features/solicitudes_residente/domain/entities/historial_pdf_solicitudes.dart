import 'package:equatable/equatable.dart';

enum TipoHistorialPdfSolicitudes { diario, mensual }

/// PDF con los solicitudes de residente recibidas y decididas de un día o un mes, guardado
/// en el servidor.
class HistorialPdfSolicitudesGuardado extends Equatable {
  const HistorialPdfSolicitudesGuardado({
    required this.tipo,
    required this.clave,
    this.tamano,
    this.generadoEn,
  });

  final TipoHistorialPdfSolicitudes tipo;

  /// `AAAA-MM-DD` en los diarios, `AAAA-MM` en los mensuales.
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  @override
  List<Object?> get props => [tipo, clave, tamano, generadoEn];
}
