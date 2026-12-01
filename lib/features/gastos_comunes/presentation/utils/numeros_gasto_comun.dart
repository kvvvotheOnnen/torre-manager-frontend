double? parseDecimal(String? texto) {
  if (texto == null) return null;

  final limpio = texto
      .trim()
      .replaceAll('%', '')
      .replaceAll(r'$', '')
      .replaceAll(' ', '');

  if (limpio.isEmpty) return null;

  final tieneComa = limpio.contains(',');
  final tienePunto = limpio.contains('.');

  if (tieneComa && tienePunto) return null;

  final separador = tieneComa ? ',' : '.';
  final partes = limpio.split(separador);

  if (partes.length > 2) return null;

  final normalizado = limpio.replaceAll(',', '.');
  final valor = double.tryParse(normalizado);

  if (valor == null || !valor.isFinite) return null;

  return valor;
}

double? parsePorcentaje(String? texto) {
  final valor = parseDecimal(texto);

  if (valor == null || valor < 0 || valor > 100) return null;

  return valor;
}

int? parseMontoClp(String? texto) {
  if (texto == null) return null;

  final digitos = texto.replaceAll(RegExp(r'[^0-9]'), '');

  if (digitos.isEmpty) return null;

  final valor = int.tryParse(digitos);

  if (valor == null || valor < 0) return null;

  return valor;
}

String formatearPorcentaje(double valor, {int maxDecimales = 6}) {
  return formatearDecimal(valor, maxDecimales: maxDecimales);
}

String formatearDecimal(double valor, {int maxDecimales = 2}) {
  var texto = valor.toStringAsFixed(maxDecimales);
  texto = texto.replaceFirst(RegExp(r'\.?0+$'), '');

  if (texto.isEmpty) texto = '0';

  return texto.replaceAll('.', ',');
}

String formatearMontoClp(int valor) {
  final digitos = valor.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digitos[i]);
  }

  return '${valor < 0 ? '-' : ''}$buffer';
}
