import 'package:equatable/equatable.dart';

class CambioCampoGastoComun extends Equatable {
  const CambioCampoGastoComun({
    required this.campo,
    required this.etiqueta,
    required this.antes,
    required this.despues,
    required this.formato,
  });

  final String campo;
  final String etiqueta;
  final Object? antes;
  final Object? despues;
  final String formato;

  @override
  List<Object?> get props => [campo, etiqueta, antes, despues, formato];
}
