String texto(dynamic valor) => valor?.toString() ?? '';

String? textoOpcional(dynamic valor) {
  if (valor == null) return null;
  final texto = valor.toString().trim();
  return texto.isEmpty ? null : texto;
}

int entero(dynamic valor) {
  if (valor is int) return valor;
  if (valor is num) return valor.toInt();
  return int.tryParse(valor?.toString() ?? '') ?? 0;
}

bool booleano(dynamic valor) {
  return valor == true || valor == 1 || valor == '1' || valor == 'true';
}

DateTime fechaRequerida(dynamic valor) {
  return DateTime.tryParse(valor?.toString() ?? '') ?? DateTime.now();
}

DateTime? fechaOpcional(dynamic valor) {
  final texto = textoOpcional(valor);
  return texto == null ? null : DateTime.tryParse(texto);
}
