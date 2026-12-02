String? textoOpcional(dynamic valor) {
  if (valor == null) return null;
  final texto = '$valor'.trim();
  return texto.isEmpty ? null : texto;
}

String textoRequerido(dynamic valor) => textoOpcional(valor) ?? '';

int entero(dynamic valor) {
  if (valor is num) return valor.toInt();
  return int.tryParse('${valor ?? ''}') ?? 0;
}

bool booleano(dynamic valor) => valor == true;

DateTime? fechaOpcional(dynamic valor) {
  final texto = textoOpcional(valor);
  return texto == null ? null : DateTime.tryParse(texto);
}

DateTime fechaRequerida(dynamic valor) {
  final fecha = fechaOpcional(valor);
  if (fecha == null) {
    throw const FormatException('Respuesta inesperada del servidor.');
  }
  return DateTime(fecha.year, fecha.month, fecha.day);
}

Map<String, dynamic> mapa(dynamic valor) {
  if (valor is Map) return Map<String, dynamic>.from(valor);
  return const <String, dynamic>{};
}
