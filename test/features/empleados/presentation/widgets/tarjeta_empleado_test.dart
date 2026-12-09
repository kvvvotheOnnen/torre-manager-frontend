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
  sueldoBruto: 600000,
);

Widget _app(Empleado empleado, {VoidCallback? onEliminar}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: TarjetaEmpleado(
          empleado: empleado,
          ocupado: false,
          onEliminar: onEliminar ?? () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('muestra los datos del trabajador sin sueldo', (tester) async {
    await tester.pumpWidget(_app(_empleado));

    expect(find.text('María Pérez'), findsOneWidget);
    expect(find.text('Personal de limpieza'), findsOneWidget);
    expect(find.textContaining('RUT'), findsOneWidget);
    expect(find.text('Sueldo bruto'), findsNothing);
    expect(find.text('Actualizar sueldo'), findsNothing);
    expect(find.text('Editar sueldo'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining(r'$600.000'), findsNothing);
  });

  testWidgets('permite eliminar al trabajador', (tester) async {
    var eliminado = false;

    await tester.pumpWidget(
      _app(_empleado, onEliminar: () => eliminado = true),
    );

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(eliminado, isTrue);
  });
}
