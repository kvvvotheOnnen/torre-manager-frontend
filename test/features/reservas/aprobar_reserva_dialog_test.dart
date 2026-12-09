import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/reserva.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/aprobar_reserva_dialog.dart';

Reserva _reserva() {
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
    estado: EstadoReserva.pendiente,
    estadoEtiqueta: EstadoReserva.pendiente.etiqueta,
    monto: null,
    estadoPago: null,
    estadoPagoEtiqueta: null,
    pagoExpiraEn: null,
    pagadoEn: null,
    precioReferencia: null,
    motivoRechazo: null,
    decididoPorNombre: null,
    decididoEn: null,
    creadoEn: null,
    esPropia: false,
    puedeCancelar: false,
    puedePagar: false,
  );
}

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int? resultado;

  Future<void> _abrir() async {
    final monto = await AprobarReservaDialog.mostrar(
      context,
      reserva: _reserva(),
      precioReferencia: 25000,
    );
    if (!mounted) return;
    setState(() => resultado = monto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: _abrir,
          child: const Text('Abrir'),
        ),
      ),
    );
  }
}

Future<_HostState> _abrir(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: _Host()));
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();

  return tester.state<_HostState>(find.byType(_Host));
}

void main() {
  testWidgets('advierte cuando el monto supera el doble del referencia', (
    tester,
  ) async {
    await _abrir(tester);

    await tester.tap(find.text('Modificar precio de esta reserva'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '60000');
    await tester.pumpAndSettle();

    expect(
      find.textContaining('supera en más del 100%'),
      findsOneWidget,
    );

    final boton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Aprobar'),
    );
    expect(boton.onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Aprobar'));
    await tester.pumpAndSettle();

    final host = tester.state<_HostState>(find.byType(_Host));
    expect(host.resultado, 60000);
  });

  testWidgets('advierte cuando el monto es más de 50% inferior', (
    tester,
  ) async {
    await _abrir(tester);

    await tester.tap(find.text('Modificar precio de esta reserva'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '10000');
    await tester.pumpAndSettle();

    expect(
      find.textContaining('más de un 50% inferior'),
      findsOneWidget,
    );
  });
}
