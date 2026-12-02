import 'package:equatable/equatable.dart';

class MultaGastoComun extends Equatable {
  const MultaGastoComun({
    required this.descripcion,
    required this.monto,
    required this.periodo,
  });

  final String descripcion;
  final int monto;
  final String periodo;

  @override
  List<Object?> get props => [descripcion, monto, periodo];
}
