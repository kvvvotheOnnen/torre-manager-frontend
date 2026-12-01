import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/gastos_comunes/data/models/estado_cuenta_gasto_comun_dto.dart';

void main() {
  test('parsea boletas, pagos, multas, atrasos y resumen', () {
    final estado = EstadoCuentaGastoComunDto.fromJson({
      'boletas': [
        {
          'id': 1,
          'periodo': '2026-12',
          'periodo_nombre': 'diciembre 2026',
          'unidad_principal_id': 10,
          'unidad_identificador': 'Unidad-202',
          'agrupacion': 'Edificio',
          'clasificacion': 'Estándar',
          'alicuota': 0.4,
          'cobro_ordinario': 40000,
          'cobro_extraordinario': 0,
          'cobro_fondo_reserva': 2000,
          'cobro_consumo': 0,
          'monto_uso_instalaciones': 0,
          'monto_multas': 1000,
          'saldo_anterior': 0,
          'interes_mora': 0,
          'total_mes': 43000,
          'total_a_pagar': 43000,
          'estado': 'pendiente',
        },
      ],
      'pagos': [
        {
          'id': 5,
          'boleta_id': 1,
          'periodo': '2026-11',
          'periodo_nombre': 'noviembre 2026',
          'unidad_principal_id': 10,
          'unidad_identificador': 'Unidad-202',
          'agrupacion': 'Edificio',
          'usuario': 'Residente Demo',
          'monto': 45000,
          'estado': 'aprobado',
          'response_code': 0,
          'estado_transbank': 'AUTHORIZED',
          'authorization_code': '123456',
          'payment_type_code': 'VN',
          'installments_number': 0,
          'card_last4': '6623',
          'transaccion_en': '2026-11-05T12:00:00Z',
          'pagado_en': '2026-11-05T12:00:00Z',
          'creado_en': '2026-11-05T11:58:00Z',
        },
      ],
      'multas': {
        'total': 1000,
        'detalle': [
          {
            'descripcion': 'Ruidos molestos',
            'monto': 1000,
            'periodo': '2026-12',
          },
        ],
      },
      'atrasos': {'total': 43000, 'boletas': <dynamic>[]},
      'resumen': {'total_pendiente': 43000, 'total_pagado': 45000},
    }).toEntity();

    expect(estado.boletas, hasLength(1));
    expect(estado.pagos, hasLength(1));
    expect(estado.pagos.first.aprobado, isTrue);
    expect(estado.multasTotal, 1000);
    expect(estado.multasDetalle.first.descripcion, 'Ruidos molestos');
    expect(estado.atrasosTotal, 43000);
    expect(estado.totalPendiente, 43000);
    expect(estado.totalPagado, 45000);
  });

  test('tolera estado de cuenta vacío', () {
    final estado = EstadoCuentaGastoComunDto.fromJson({}).toEntity();

    expect(estado.boletas, isEmpty);
    expect(estado.pagos, isEmpty);
    expect(estado.multasTotal, 0);
    expect(estado.atrasosTotal, 0);
  });
}
