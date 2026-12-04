import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/data/models/cambio_unidad_historial_dto.dart';
import 'package:torre_manager_frontend/features/cambio_unidad_residente/data/models/unidad_con_ocupantes_dto.dart';

void main() {
  test('parsea un cambio del historial con su detalle', () {
    final dto = CambioUnidadHistorialDto.fromJson({
      'id': '3',
      'usuario': 'Admin Demo',
      'tipo': 'liberar',
      'resumen': 'Unidad Torre A · 204 liberada (2 ocupantes).',
      'creado_en': '2026-12-03T12:30:00+00:00',
      'datos': {
        'unidad': {'identificador': '204', 'agrupacion': 'Torre A'},
        'ocupantes': [
          {'nombre': 'Ana Pérez', 'tipo_vinculo': 'residente'},
          {'nombre': 'Luis Pérez', 'tipo_vinculo': 'familiar'},
        ],
      },
    });

    final cambio = dto.toEntity();

    expect(cambio.id, '3');
    expect(cambio.usuario, 'Admin Demo');
    expect(cambio.tipo, 'liberar');
    expect(cambio.creadoEn, isNotNull);
    expect(cambio.datos['unidad'], isA<Map<String, dynamic>>());
    expect(cambio.datos['ocupantes'], hasLength(2));
  });

  test('parsea una unidad con propietario y ocupantes activos', () {
    final dto = UnidadConOcupantesDto.fromJson({
      'id': '10',
      'identificador': '204',
      'agrupacion': 'Torre A',
      'disponible': false,
      'propietario': {
        'id': 'v-1',
        'unidad_principal_id': '10',
        'unidad': '204',
        'agrupacion': 'Torre A',
        'usuario_id': 'u-1',
        'usuario_nombre': 'Luis Pérez',
        'usuario_rut': '11111111-1',
        'usuario_email': 'luis@example.test',
        'tipo_vinculo': 'propietario',
        'fecha_inicio': '2026-01-01',
      },
      'ocupantes': [
        {
          'id': 'v-2',
          'unidad_principal_id': '10',
          'unidad': '204',
          'agrupacion': 'Torre A',
          'usuario_id': 'u-2',
          'usuario_nombre': 'Ana Pérez',
          'usuario_rut': '22222222-2',
          'usuario_email': 'ana@example.test',
          'tipo_vinculo': 'residente',
          'fecha_inicio': '2026-02-01',
        },
      ],
    });

    final unidad = dto.toEntity();

    expect(unidad.id, '10');
    expect(unidad.identificador, '204');
    expect(unidad.agrupacion, 'Torre A');
    expect(unidad.disponible, isFalse);
    expect(unidad.propietario?.usuarioNombre, 'Luis Pérez');
    expect(unidad.propietario?.tipoVinculo, 'propietario');
    expect(unidad.ocupantes, hasLength(1));
    expect(unidad.ocupantes.first.usuarioNombre, 'Ana Pérez');
    expect(unidad.ocupantes.first.usuarioRut, '22222222-2');
    expect(unidad.etiqueta, 'Torre A · 204');
    expect(unidad.textoBusqueda, contains('Ana Pérez'));
  });

  test('parsea una unidad disponible sin ocupantes ni propietario', () {
    final dto = UnidadConOcupantesDto.fromJson({
      'id': '11',
      'identificador': '305',
      'agrupacion': null,
      'disponible': true,
      'propietario': null,
      'ocupantes': [],
    });

    final unidad = dto.toEntity();

    expect(unidad.disponible, isTrue);
    expect(unidad.propietario, isNull);
    expect(unidad.ocupantes, isEmpty);
    expect(unidad.etiqueta, '305');
  });
}
