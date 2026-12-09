import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/reserva.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/reserva_card.dart';

Reserva _reserva({
  required EstadoReserva estado,
  EstadoPagoReserva? estadoPago,
  String estadoEtiqueta = 'Aprobada',
}) {
  return Reserva(
    id: '1',
    proyectoId: 'proyecto-1',
    espacioId: 'espacio-1',
    espacioNombre: 'Quincho',
    unidadPrincipalId: 'unidad-1',
    unidadIdentificador: 'Unidad 801',
    usuarioId: 'usuario-1',
    solicitanteNombre: 'Ana Pérez',
    fecha: DateTime(2026, 12, 20),
    cantidadPersonas: 4,
    motivo: 'Cumpleaños familiar',
    nombreResponsable: 'Ana Pérez',
    estado: estado,
    estadoEtiqueta: estadoEtiqueta,
    monto: 30000,
    estadoPago: estadoPago,
    estadoPagoEtiqueta: estadoPago?.etiqueta,
    pagoExpiraEn: null,
    pagadoEn: null,
    precioReferencia: 25000,
    motivoRechazo: null,
    decididoPorNombre: null,
    decididoEn: null,
    creadoEn: null,
    esPropia: true,
    puedeCancelar: false,
    puedePagar: estadoPago == EstadoPagoReserva.pendiente,
  );
}

Future<void> _mostrar(WidgetTester tester, Reserva reserva) async {
  tester.view.physicalSize = const Size(900, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 760,
            child: ReservaCard(reserva: reserva, onTap: () {}),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra pago pendiente en una reserva aprobada', (
    tester,
  ) async {
    await _mostrar(
      tester,
      _reserva(
        estado: EstadoReserva.aprobada,
        estadoPago: EstadoPagoReserva.pendiente,
      ),
    );

    expect(find.text('Aprobada con pago pendiente'), findsOneWidget);
  });

  testWidgets('muestra Pagada cuando el pago fue aprobado', (tester) async {
    await _mostrar(
      tester,
      _reserva(
        estado: EstadoReserva.aprobada,
        estadoPago: EstadoPagoReserva.aprobado,
      ),
    );

    expect(find.text('Pagada'), findsOneWidget);
  });

  testWidgets('mantiene Aprobada en reservas legacy sin cobro', (tester) async {
    await _mostrar(tester, _reserva(estado: EstadoReserva.aprobada));

    expect(find.text('Aprobada'), findsOneWidget);
  });
}
