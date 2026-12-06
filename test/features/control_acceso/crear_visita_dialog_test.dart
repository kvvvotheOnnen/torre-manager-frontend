import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/unidad_disponible.dart';
import 'package:torre_manager_frontend/features/control_acceso/presentation/widgets/crear_visita_dialog.dart';

const _unidad = UnidadDisponible(
  id: 'unidad-1',
  identificador: 'Edificio-801',
  agrupacion: 'Edificio',
);

class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () =>
                CrearVisitaDialog.mostrar(context, unidades: const [_unidad]),
            child: const Text('Abrir diálogo'),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('abre el selector de hora en modo entrada manual', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark(), home: const _Host()),
    );

    await tester.tap(find.text('Abrir diálogo'));
    await tester.pumpAndSettle();
    final camposFormulario = find.byType(TextField).evaluate().length;

    await tester.tap(find.text('Desde 18:00'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(camposFormulario + 2));
  });
}
