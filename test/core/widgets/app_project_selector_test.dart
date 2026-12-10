import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/widgets/top_bar.dart';

void main() {
  testWidgets('muestra las unidades del proyecto y notifica el cambio', (
    tester,
  ) async {
    String? elegido;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AppProjectSelector(
              projects: const [
                ProjectOption(
                  id: '1',
                  nombre: 'Alfa',
                  detalle: '1203 · Torre A',
                ),
                ProjectOption(
                  id: '2',
                  nombre: 'Beta',
                  detalle: '501 · Torre B',
                ),
              ],
              value: '1',
              onChanged: (id) => elegido = id,
            ),
          ),
        ),
      ),
    );

    expect(
      find.textContaining('1203 · Torre A', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.textContaining('Alfa', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Beta', findRichText: true).last);
    await tester.pumpAndSettle();

    expect(elegido, '2');
  });

  testWidgets('no notifica si se elige el mismo proyecto', (tester) async {
    String? elegido;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 400,
            child: AppProjectSelector(
              projects: const [
                ProjectOption(id: '1', nombre: 'Alfa'),
                ProjectOption(id: '2', nombre: 'Beta'),
              ],
              value: '1',
              onChanged: (id) => elegido = id,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.textContaining('Alfa', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Alfa', findRichText: true).last);
    await tester.pumpAndSettle();

    expect(elegido, isNull);
  });
}
