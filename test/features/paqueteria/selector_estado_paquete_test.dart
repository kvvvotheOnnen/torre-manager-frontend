import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/paqueteria/presentation/widgets/selector_estado_paquete.dart';

void main() {
  testWidgets('muestra el conteo de pendientes y permite cambiar de vista', (
    tester,
  ) async {
    var seleccionado = EstadoPaqueteVista.pendientes;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SelectorEstadoPaquete(
              seleccionado: seleccionado,
              pendientes: 2,
              onSeleccionado: (vista) => setState(() => seleccionado = vista),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pendientes'), findsOneWidget);
    expect(find.text('Retirados'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsNothing);
    expect(find.byType(Badge), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);

    await tester.tap(find.text('Retirados'));
    await tester.pump();

    expect(seleccionado, EstadoPaqueteVista.retirados);
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });

  testWidgets('oculta los badges cuando no hay paquetes', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SelectorEstadoPaquete(
            seleccionado: EstadoPaqueteVista.pendientes,
            pendientes: 0,
            onSeleccionado: _sinAccion,
          ),
        ),
      ),
    );

    expect(find.byType(Badge), findsNothing);
  });
}

void _sinAccion(EstadoPaqueteVista vista) {}
