import 'package:equatable/equatable.dart';

enum TipoHistorialCambioUnidad { diario, mensual }

/// PDF con los cambios, liberaciones y anexos de unidad de un día o un mes, guardado
/// en el servidor.
class HistorialCambioUnidadGuardado extends Equatable {
  const HistorialCambioUnidadGuardado({
    required this.tipo,
    required this.clave,
    this.tamano,
    this.generadoEn,
  });

  final TipoHistorialCambioUnidad tipo;

  /// `AAAA-MM-DD` en los diarios, `AAAA-MM` en los mensuales.
  final String clave;
  final int? tamano;
  final DateTime? generadoEn;

  @override
  List<Object?> get props => [tipo, clave, tamano, generadoEn];
}
