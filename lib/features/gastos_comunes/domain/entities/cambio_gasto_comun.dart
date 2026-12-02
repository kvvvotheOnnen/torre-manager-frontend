import 'package:equatable/equatable.dart';

import 'cambio_campo_gasto_comun.dart';

class CambioGastoComun extends Equatable {
  const CambioGastoComun({
    required this.id,
    required this.usuario,
    required this.tipo,
    required this.resumen,
    required this.creadoEn,
    this.cambios = const [],
  });

  final String id;
  final String? usuario;
  final String tipo;
  final String resumen;
  final DateTime? creadoEn;
  final List<CambioCampoGastoComun> cambios;

  @override
  List<Object?> get props => [id, usuario, tipo, resumen, creadoEn, cambios];
}
