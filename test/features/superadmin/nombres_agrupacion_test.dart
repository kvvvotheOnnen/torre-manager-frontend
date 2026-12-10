import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/services/nombres_agrupacion.dart';

void main() {
  test('detecta nombres duplicados sin distinguir mayúsculas ni espacios', () {
    expect(
      nombreAgrupacionDuplicado(' Torre A ', ['Torre B', 'torre a']),
      isTrue,
    );
  });

  test(
    'ignora nombres vacíos y no duplica contra sí mismo si no está en la lista',
    () {
      expect(nombreAgrupacionDuplicado('', ['Torre A']), isFalse);
      expect(nombreAgrupacionDuplicado('   ', ['Torre A']), isFalse);
      expect(nombreAgrupacionDuplicado('Torre B', ['Torre A']), isFalse);
    },
  );
}
