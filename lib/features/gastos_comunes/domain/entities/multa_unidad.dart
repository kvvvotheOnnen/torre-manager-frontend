import 'package:equatable/equatable.dart';

class MultaUnidad extends Equatable {
  const MultaUnidad({
    required this.id,
    required this.proyectoId,
    required this.unidadPrincipalId,
    required this.unidadIdentificador,
    required this.agrupacion,
    required this.monto,
    required this.motivo,
    required this.estado,
    required this.creadoPor,
    required this.creadoEn,
    this.eliminadaPor,
    this.eliminadaEn,
    this.pagadaEn,
  });

  final String id;
  final String proyectoId;
  final String unidadPrincipalId;
  final String unidadIdentificador;
  final String? agrupacion;
  final int monto;
  final String motivo;
  final String estado;
  final String? creadoPor;
  final DateTime? creadoEn;
  final String? eliminadaPor;
  final DateTime? eliminadaEn;
  final DateTime? pagadaEn;

  bool get pendiente => estado == 'pendiente';
  bool get pagada => estado == 'pagada';
  bool get eliminada => estado == 'eliminada';

  String get etiquetaUnidad {
    final grupo = agrupacion;
    return grupo == null || grupo.isEmpty
        ? unidadIdentificador
        : '$grupo · $unidadIdentificador';
  }

  @override
  List<Object?> get props => [
    id,
    proyectoId,
    unidadPrincipalId,
    unidadIdentificador,
    agrupacion,
    monto,
    motivo,
    estado,
    creadoPor,
    creadoEn,
    eliminadaPor,
    eliminadaEn,
    pagadaEn,
  ];
}
