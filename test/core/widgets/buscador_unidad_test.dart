import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/widgets/buscador_unidad.dart';

void main() {
  testWidgets('filtra, selecciona y limpia una unidad', (tester) async {
    String? seleccionada;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: BuscadorUnidad<String>(
                items: const ['Edificio-1001', 'Edificio-1002', 'Casa-5'],
                seleccionado: seleccionada,
                onSeleccionado: (valor) => seleccionada = valor,
                etiqueta: (item) => item,
                textoBusqueda: (item) => item,
                label: 'Unidad',
                contadorSuffix: 'unidades cargadas',
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    expect(find.text('Edificio-1001'), findsOneWidget);
    expect(find.text('Casa-5'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '1002');
    await tester.pumpAndSettle();
    expect(find.text('Edificio-1001'), findsNothing);
    expect(find.text('Edificio-1002'), findsOneWidget);

    await tester.tap(find.text('Edificio-1002'));
    await tester.pumpAndSettle();
    expect(seleccionada, 'Edificio-1002');
    expect(find.text('Edificio-1002'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    expect(seleccionada, isNull);
    expect(find.text('Edificio-1002'), findsNothing);
  });
}
