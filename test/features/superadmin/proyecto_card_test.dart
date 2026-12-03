import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/resumen_proyecto.dart';
import 'package:torre_manager_frontend/features/superadmin/presentation/widgets/proyecto_card.dart';

const _proyecto = ResumenProyecto(
  id: '1',
  nombre: 'Proyecto Demo',
  descripcion: 'Edificio residencial de prueba',
  agrupaciones: 3,
  unidadesPrincipales: 48,
  unidadesAccesorias: 12,
);

void main() {
  testWidgets('muestra la información del proyecto sin desbordarse', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var abierto = false;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            body: SizedBox(
              width: 320,
              height: 320,
              child: ProyectoCard(
                proyecto: _proyecto,
                onTap: () => abierto = true,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Proyecto Demo'), findsOneWidget);
    expect(find.text('Edificio residencial de prueba'), findsOneWidget);
    expect(find.text('Agrup.'), findsOneWidget);
    expect(find.text('Unidades'), findsOneWidget);
    expect(find.text('Accesorias'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(ProyectoCard));
    expect(abierto, isTrue);
  });
}
