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

const _proyectoLargo = ResumenProyecto(
  id: '2',
  nombre: 'Proyecto con descripción larga',
  descripcion:
      'Un recinto residencial con torres, áreas comunes, estacionamientos '
      'y una descripción suficientemente larga para ocupar varias líneas.',
  agrupaciones: 12,
  unidadesPrincipales: 340,
  unidadesAccesorias: 96,
);

void _configurarVista(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpCard(
  WidgetTester tester,
  ResumenProyecto proyecto, {
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: ProyectoCard(proyecto: proyecto, onTap: onTap ?? () {}),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('muestra la información del proyecto sin desbordarse', (
    tester,
  ) async {
    _configurarVista(tester);
    var abierto = false;

    await _pumpCard(tester, _proyecto, onTap: () => abierto = true);

    expect(find.text('Proyecto Demo'), findsOneWidget);
    expect(find.text('Edificio residencial de prueba'), findsOneWidget);
    expect(find.text('Agrup.'), findsOneWidget);
    expect(find.text('Unidades'), findsOneWidget);
    expect(find.text('Accesorias'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(ProyectoCard));
    expect(abierto, isTrue);
  });

  testWidgets('se adapta a una descripción larga sin desbordarse', (
    tester,
  ) async {
    _configurarVista(tester);

    await _pumpCard(tester, _proyectoLargo);

    expect(find.text('Proyecto con descripción larga'), findsOneWidget);
    expect(find.text('Agrup.'), findsOneWidget);
    expect(find.text('Unidades'), findsOneWidget);
    expect(find.text('Accesorias'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
