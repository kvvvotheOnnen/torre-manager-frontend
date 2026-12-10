import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/tipo_condominio.dart';

void main() {
  test('solo torres y edificio pueden crearse', () {
    expect(TipoCondominio.creables, [
      TipoCondominio.torres,
      TipoCondominio.edificio,
    ]);

    expect(TipoCondominio.torres.puedeCrearse, isTrue);
    expect(TipoCondominio.edificio.puedeCrearse, isTrue);
    expect(TipoCondominio.casas.puedeCrearse, isFalse);
    expect(TipoCondominio.mixto.puedeCrearse, isFalse);
  });

  test('el parseo conserva los tipos existentes', () {
    expect(tipoCondominioFromString('casas'), TipoCondominio.casas);
    expect(tipoCondominioFromString('mixto'), TipoCondominio.mixto);
  });
}
