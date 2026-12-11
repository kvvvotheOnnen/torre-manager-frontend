import 'package:equatable/equatable.dart';

enum TipoHistorialQuincho { diario, mensual }

/// PDF con los movimientos de reservas (quincho y otros espacios) de un día o un mes, guardado
/// en el servidor.
class HistorialQuinchoGuardado extends Equatable {
  const HistorialQuinchoGuardado({
    required this.tipo,
    required this.clave,
    this.tamano,
    this.generadoEn,
  });

  final TipoHistorialQuincho tipo;

  /// `AAAA-MM-DD` en los diarios, `AAAA-MM` en los mensuales.
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  @override
  List<Object?> get props => [tipo, clave, tamano, generadoEn];
}
