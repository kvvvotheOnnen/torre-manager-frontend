import 'package:equatable/equatable.dart';

class CambioGastoComun extends Equatable {
  const CambioGastoComun({
    required this.id,
    required this.usuario,
    required this.tipo,
    required this.resumen,
    required this.creadoEn,
  });

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;

  @override
  List<Object?> get props => [id, usuario, tipo, resumen, creadoEn];
}
