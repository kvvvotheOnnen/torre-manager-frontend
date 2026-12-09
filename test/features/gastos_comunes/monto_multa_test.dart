import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/utils/monto_multa.dart';

void main() {
  test('valida el rango permitido para una multa', () {
    expect(validarMontoMulta(null), 'Ingresa un monto válido.');
    expect(validarMontoMulta(0), 'La multa mínima es de \$100.');
    expect(validarMontoMulta(99), 'La multa mínima es de \$100.');
    expect(validarMontoMulta(100), isNull);
    expect(validarMontoMulta(30000), isNull);
    expect(validarMontoMulta(10000000), isNull);
    expect(
      validarMontoMulta(10000001),
      'La multa máxima es de \$10.000.000.',
    );
  });
}
