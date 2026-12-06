import 'package:flutter/services.dart';

/// Formatea un monto entero con separador de miles, sin símbolo de moneda.
String formatearMonto(int valor) {
  return _agruparDigitos(valor.abs().toString());
}

String formatearPrecio(int valor) {
  return '\$${valor < 0 ? '-' : ''}${formatearMonto(valor)}';
}

String formatearFecha(DateTime? fecha) {
  if (fecha == null) {
    return '';
  }

  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year}';
}

String _agruparDigitos(String digitos) {
  final buffer = StringBuffer();

  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digitos[i]);
  }

  return buffer.toString();
}

/// Da formato de miles al precio mientras el usuario escribe.
///
/// El campo conserva solo dígitos y el cursor se mantiene junto al dígito
/// que el usuario estaba editando.
class FormateadorPrecio extends TextInputFormatter {
  const FormateadorPrecio();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final texto = newValue.text;
    if (texto.isEmpty) {
      return newValue.copyWith(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
      );
    }

    final digitos = texto.replaceAll(RegExp(r'\D'), '');
    if (digitos.isEmpty) {
      return newValue.copyWith(
        text: '',
        selection: const TextSelection.collapsed(offset: 0),
      );
    }

    final sinCeros = digitos.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final formateado = _agruparDigitos(sinCeros);

    if (formateado == texto) {
      return newValue;
    }

    final cursorOriginal = newValue.selection.isValid
        ? newValue.selection.baseOffset.clamp(0, texto.length).toInt()
        : texto.length;
    final digitosAntes = texto
        .substring(0, cursorOriginal)
        .replaceAll(RegExp(r'\D'), '')
        .length;

    var cursor = formateado.length;
    if (digitosAntes == 0) {
      cursor = 0;
    } else {
      var vistos = 0;
      for (var i = 0; i < formateado.length; i++) {
        if (RegExp(r'\d').hasMatch(formateado[i])) {
          vistos++;
          if (vistos == digitosAntes) {
            cursor = i + 1;
            break;
          }
        }
      }
    }

    return TextEditingValue(
      text: formateado,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
