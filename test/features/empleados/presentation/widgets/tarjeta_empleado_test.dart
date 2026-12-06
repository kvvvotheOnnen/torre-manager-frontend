import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/empleados/domain/entities/empleado.dart';
import 'package:torre_manager_frontend/features/empleados/presentation/widgets/tarjeta_empleado.dart';

const _empleado = Empleado(
  id: '1',
  nombreCompleto: 'María Pérez',
  ocupacion: 'Personal de limpieza',
  rut: '12345678-5',
  telefono: '999999999',
  telefonoEmergencia: '888888888',
  sueldoBruto: null,
);

Widget _app(Empleado empleado, {required ValueChanged<int> onSueldo}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: TarjetaEmpleado(
          empleado: empleado,
          ocupado: false,
          onActualizarSueldo: onSueldo,
          onEliminar: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('confirma y formatea el sueldo antes de actualizar', (
    tester,
  ) async {
    int? montoConfirmado;

    await tester.pumpWidget(
      _app(_empleado, onSueldo: (monto) => montoConfirmado = monto),
    );

    await tester.enterText(find.byType(TextField), '550000');
    await tester.pump();
    await tester.tap(find.text('Actualizar sueldo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('\$550.000'), findsOneWidget);

    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();

    expect(montoConfirmado, 550000);
  });

  testWidgets('bloquea el sueldo y permite editarlo', (tester) async {
    const conSueldo = Empleado(
      id: '1',
      nombreCompleto: 'María Pérez',
      ocupacion: 'Personal de limpieza',
      rut: '12345678-5',
      telefono: '999999999',
      telefonoEmergencia: '888888888',
      sueldoBruto: 600000,
    );

    await tester.pumpWidget(_app(conSueldo, onSueldo: (_) {}));

    expect(find.text('Personal de limpieza'), findsOneWidget);
    expect(find.text('\$600.000'), findsOneWidget);
    expect(find.text('Editar sueldo'), findsOneWidget);

    await tester.tap(find.text('Editar sueldo'));
    await tester.pumpAndSettle();

    final campo = tester.widget<TextField>(find.byType(TextField));
    expect(campo.controller?.text, '600000');
    expect(find.text('Cancelar'), findsOneWidget);
  });
}
