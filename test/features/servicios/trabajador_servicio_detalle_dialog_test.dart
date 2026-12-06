import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/servicios/domain/entities/tipo_servicio.dart';
import 'package:torre_manager_frontend/features/servicios/domain/entities/trabajador_servicio.dart';
import 'package:torre_manager_frontend/features/servicios/presentation/widgets/trabajador_servicio_detalle_dialog.dart';

const _trabajadorSinFoto = TrabajadorServicio(
  id: '1',
  nombre: 'Carlos Ramírez',
  nombreEmpresa: 'Ramírez Servicios SpA',
  telefono: '+56912345678',
  tipo: TipoServicio.maestro,
  descripcion:
      'Reparaciones generales, instalaciones eléctricas menores, '
      'mantención de gasfitería y terminaciones. Atención de lunes a sábado.',
  fotoUrl: null,
);

void main() {
  testWidgets('sin foto muestra un encabezado compacto y toda la información', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var edito = false;
    var elimino = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => TrabajadorServicioDetalleDialog.mostrar(
                  context,
                  trabajador: _trabajadorSinFoto,
                  onEditar: () => edito = true,
                  onEliminar: () => elimino = true,
                ),
                child: const Text('Abrir detalle'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir detalle'));
    await tester.pumpAndSettle();

    expect(find.text('Carlos Ramírez'), findsOneWidget);
    expect(find.text('Ramírez Servicios SpA'), findsNWidgets(2));
    expect(find.text('Maestro'), findsNWidgets(2));
    expect(find.text('+56 9 1234 5678'), findsOneWidget);
    expect(find.textContaining('Reparaciones generales'), findsOneWidget);
    expect(find.text('Sin imagen'), findsOneWidget);
    expect(find.text('Este servicio no tiene foto'), findsOneWidget);

    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(edito, isTrue);
    expect(find.text('Carlos Ramírez'), findsNothing);

    await tester.tap(find.text('Abrir detalle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(elimino, isTrue);
  });
}
