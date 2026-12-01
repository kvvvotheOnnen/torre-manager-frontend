import 'package:equatable/equatable.dart';

class PuntoRecaudacionGastoComun extends Equatable {
  const PuntoRecaudacionGastoComun({
    required this.periodo,
    required this.nombre,
    required this.montoRecaudado,
    required this.unidadesPagadas,
    required this.totalUnidades,
  });

  final String periodo;
  final String nombre;
  final int montoRecaudado;
  final int unidadesPagadas;
  final int totalUnidades;

  @override
  List<Object?> get props => [
    periodo,
    nombre,
    montoRecaudado,
    unidadesPagadas,
    totalUnidades,
  ];
}
