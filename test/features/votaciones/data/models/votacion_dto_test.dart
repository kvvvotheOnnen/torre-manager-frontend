import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/votaciones/data/models/votacion_dto.dart';
import 'package:torre_manager_frontend/features/votaciones/domain/entities/estado_votacion.dart';

void main() {
  test('parsea una votación activa sin resultados', () {
    final dto = VotacionDto.fromJson({
      'id': 1,
      'titulo': 'Cambio de proveedor de gas',
      'descripcion': 'Decidir si cambiamos de proveedor.',
      'fecha_inicio': '2026-12-07',
      'fecha_fin': '2026-12-14',
      'estado': 'activa',
      'opciones': [
        {'id': 1, 'etiqueta': 'Apruebo', 'orden': 1},
        {'id': 2, 'etiqueta': 'Rechazo', 'orden': 2},
      ],
      'total_votos': 3,
      'puede_votar': true,
      'ya_voto': false,
      'mi_opcion_id': null,
      'resultados': null,
      'creado_en': '2026-12-07T12:00:00+00:00',
    });

    final votacion = dto.toEntity();

    expect(votacion.estado, EstadoVotacion.activa);
    expect(votacion.opciones.length, 2);
    expect(votacion.opciones.first.etiqueta, 'Apruebo');
    expect(votacion.totalVotos, 3);
    expect(votacion.puedeVotar, isTrue);
    expect(votacion.yaVoto, isFalse);
    expect(votacion.miOpcion, isNull);
    expect(votacion.resultados, isNull);
    expect(votacion.fechaInicio, DateTime(2026, 12, 7));
  });

  test('parsea resultados y opción votada', () {
    final dto = VotacionDto.fromJson({
      'id': 2,
      'titulo': 'Pintura de fachada',
      'descripcion': 'Aprobar la pintura.',
      'fecha_inicio': '2026-11-01',
      'fecha_fin': '2026-11-10',
      'estado': 'cerrada',
      'opciones': [
        {'id': 10, 'etiqueta': 'Sí', 'orden': 1},
        {'id': 11, 'etiqueta': 'No', 'orden': 2},
      ],
      'total_votos': 4,
      'puede_votar': false,
      'ya_voto': true,
      'mi_opcion_id': 10,
      'resultados': [
        {'opcion_id': 10, 'etiqueta': 'Sí', 'votos': 3, 'porcentaje': 75.0},
        {'opcion_id': 11, 'etiqueta': 'No', 'votos': 1, 'porcentaje': 25.0},
      ],
      'creado_en': '2026-11-01T12:00:00+00:00',
    });

    final votacion = dto.toEntity();

    expect(votacion.estado, EstadoVotacion.cerrada);
    expect(votacion.yaVoto, isTrue);
    expect(votacion.miOpcion?.etiqueta, 'Sí');
    expect(votacion.resultados?.length, 2);
    expect(votacion.resultados?.first.porcentaje, 75.0);
  });
}
