import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/utils/formato_moneda.dart';

void main() {
  test('formatea precios CLP con separador de miles', () {
    expect(formatearPrecio(0), '\$0');
    expect(formatearPrecio(950), '\$950');
    expect(formatearPrecio(1500), '\$1.500');
    expect(formatearPrecio(150000), '\$150.000');
    expect(formatearPrecio(1234567), '\$1.234.567');
    expect(formatearMonto(0), '0');
    expect(formatearMonto(1500), '1.500');
    expect(formatearMonto(1234567), '1.234.567');
  });

  test('formatea el precio mientras se escribe y conserva el cursor', () {
    const formateador = FormateadorPrecio();

    final primero = formateador.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '1234567',
        selection: TextSelection.collapsed(offset: 7),
      ),
    );
    expect(primero.text, '1.234.567');
    expect(primero.selection.baseOffset, 9);

    final segundo = formateador.formatEditUpdate(
      primero,
      primero.copyWith(
        text: '${primero.text}8',
        selection: const TextSelection.collapsed(offset: 10),
      ),
    );
    expect(segundo.text, '12.345.678');
    expect(segundo.selection.baseOffset, 10);

    final pegado = formateador.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '\$ 001234',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );
    expect(pegado.text, '1.234');
    expect(pegado.selection.baseOffset, 5);
  });

  test('formatea fechas en formato dd/mm/aaaa', () {
    expect(formatearFecha(null), '');
    expect(formatearFecha(DateTime(2026, 11, 7)), '07/11/2026');
  });
}
