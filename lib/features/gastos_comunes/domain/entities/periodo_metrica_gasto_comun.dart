import 'package:equatable/equatable.dart';

class PeriodoMetricaGastoComun extends Equatable {
  const PeriodoMetricaGastoComun({required this.periodo, required this.nombre});

  final String periodo;
  final String nombre;

  @override
  List<Object?> get props => [periodo, nombre];
}
