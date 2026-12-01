import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/presentation/utils/numeros_gasto_comun.dart';

void main() {
  group('parsePorcentaje', () {
    test('acepta coma como separador decimal', () {
      expect(parsePorcentaje('2,3166'), closeTo(2.3166, 0.0000001));
    });

    test('acepta punto como separador decimal', () {
      expect(parsePorcentaje('2.3166'), closeTo(2.3166, 0.0000001));
    });

    test('limpia espacios y símbolo de porcentaje', () {
      expect(parsePorcentaje(' 2,3166 % '), closeTo(2.3166, 0.0000001));
    });

    test('rechaza separadores mixtos o repetidos', () {
      expect(parsePorcentaje('2.316,6'), isNull);
      expect(parsePorcentaje('1.973.335'), isNull);
    });

    test('rechaza valores fuera de rango', () {
      expect(parsePorcentaje('101'), isNull);
      expect(parsePorcentaje('-1'), isNull);
    });
  });

  group('parseMontoClp', () {
    test('acepta monto sin separadores', () {
      expect(parseMontoClp('1973335'), 1973335);
    });

    test('acepta puntos y comas como separadores de miles', () {
      expect(parseMontoClp('1.973.335'), 1973335);
      expect(parseMontoClp('1,973,335'), 1973335);
      expect(parseMontoClp(r'$ 1.973.335'), 1973335);
    });

    test('rechaza valores sin dígitos', () {
      expect(parseMontoClp('abc'), isNull);
      expect(parseMontoClp(''), isNull);
    });
  });

  group('formato', () {
    test('formatea porcentajes con coma', () {
      expect(formatearPorcentaje(2.3166), '2,3166');
      expect(formatearPorcentaje(5), '5');
    });

    test('formatea montos con separador de miles', () {
      expect(formatearMontoClp(1973335), '1.973.335');
    });
  });
}
