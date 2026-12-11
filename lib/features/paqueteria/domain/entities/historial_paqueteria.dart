import 'package:equatable/equatable.dart';

enum TipoHistorialPaqueteria { diario, mensual }

/// PDF con los ingresos y retiros de paquetes de un día o un mes, guardado
/// en el servidor.
class HistorialPaqueteriaGuardado extends Equatable {
  const HistorialPaqueteriaGuardado({
    required this.tipo,
    required this.clave,
    this.tamano,
    this.generadoEn,
  });

  final TipoHistorialPaqueteria tipo;

  /// `AAAA-MM-DD` en los diarios, `AAAA-MM` en los mensuales.
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  @override
  List<Object?> get props => [tipo, clave, tamano, generadoEn];
}
