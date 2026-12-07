import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/votaciones/presentation/widgets/crear_votacion_dialog.dart';

void main() {
  testWidgets('exige título y descripción al publicar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: CrearVotacionDialog()),
      ),
    );

    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();

    expect(find.text('El título es obligatorio.'), findsOneWidget);
    expect(find.text('La descripción es obligatoria.'), findsOneWidget);
  });
}
