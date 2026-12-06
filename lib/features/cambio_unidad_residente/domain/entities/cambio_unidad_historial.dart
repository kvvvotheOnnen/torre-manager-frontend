import 'package:equatable/equatable.dart';

class CambioUnidadHistorial extends Equatable {
  const CambioUnidadHistorial({
    required this.id,
    required this.tipo,
    required this.resumen,
    required this.datos,
    this.usuario,
    this.creadoEn,
  });

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;
  final Map<String, dynamic> datos;

  @override
  List<Object?> get props => [id, usuario, tipo, resumen, creadoEn, datos];
}
