import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/paqueteria/presentation/widgets/aviso_carnet_retiro_dialog.dart';

void main() {
  Future<bool? Function()> abrirAviso(WidgetTester tester) async {
    bool? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  resultado = await AvisoCarnetRetiroDialog.mostrar(context),
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    return () => resultado;
  }

  testWidgets('muestra el aviso de carnet de residente', (tester) async {
    await abrirAviso(tester);

    expect(
      find.text('Pídele a la persona que muestre su carnet de residente'),
      findsOneWidget,
    );
    expect(find.text('Entendido'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('Entendido confirma el retiro', (tester) async {
    final resultado = await abrirAviso(tester);

    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();

    expect(resultado(), isTrue);
    expect(find.byType(AvisoCarnetRetiroDialog), findsNothing);
  });

  testWidgets('Cancelar no confirma el retiro', (tester) async {
    final resultado = await abrirAviso(tester);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(resultado(), isFalse);
    expect(find.byType(AvisoCarnetRetiroDialog), findsNothing);
  });

  testWidgets('no se cierra tocando fuera del aviso', (tester) async {
    await abrirAviso(tester);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(AvisoCarnetRetiroDialog), findsOneWidget);
  });
}
