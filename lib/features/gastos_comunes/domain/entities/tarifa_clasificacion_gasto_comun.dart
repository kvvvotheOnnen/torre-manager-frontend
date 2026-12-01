import 'package:equatable/equatable.dart';

class TarifaClasificacionGastoComun extends Equatable {
  const TarifaClasificacionGastoComun({
    required this.clasificacionId,
    required this.nombre,
    required this.unidades,
    required this.alicuota,
  });

  final String? clasificacionId;
  final String nombre;
  final int unidades;
  final double alicuota;

  String get clave => clasificacionId ?? 'estandar';

  @override
  List<Object?> get props => [clasificacionId, nombre, unidades, alicuota];
}
