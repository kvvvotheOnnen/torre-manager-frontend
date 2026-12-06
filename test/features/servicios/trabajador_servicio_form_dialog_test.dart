import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/widgets/selector_foto.dart';
import 'package:torre_manager_frontend/features/servicios/domain/entities/tipo_servicio.dart';
import 'package:torre_manager_frontend/features/servicios/presentation/widgets/trabajador_servicio_form_dialog.dart';

void main() {
  late DatosTrabajador? resultado;

  Widget crearHost() {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () async {
                resultado = await TrabajadorServicioFormDialog.mostrar(context);
              },
              child: const Text('Abrir formulario'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> abrirFormulario(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(crearHost());
    await tester.tap(find.text('Abrir formulario'));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra el selector de imagen arriba y conserva los campos', (
    tester,
  ) async {
    resultado = null;
    await abrirFormulario(tester);

    expect(find.text('Nuevo servicio'), findsOneWidget);
    expect(find.text('Agregar imagen (opcional)'), findsOneWidget);

    final selector = tester.widget<SelectorFoto>(find.byType(SelectorFoto));
    expect(selector.altura, 300);
    expect(selector.ajuste, BoxFit.contain);
    expect(selector.fondoDesenfocado, isTrue);

    expect(find.text('Nombre de quien ofrece el servicio *'), findsOneWidget);
    expect(find.text('Empresa o servicio (opcional)'), findsOneWidget);
    expect(find.text('Número de contacto *'), findsOneWidget);
    expect(find.text('Tipo de servicio *'), findsOneWidget);
    expect(find.text('Descripción del servicio (opcional)'), findsOneWidget);

    final selectorAbajo = tester.getBottomLeft(find.byType(SelectorFoto)).dy;
    final nombreArriba = tester.getTopLeft(find.byType(TextFormField).first).dy;
    expect(selectorAbajo, lessThan(nombreArriba));

    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Agregar'), findsOneWidget);
  });

  testWidgets('valida los campos obligatorios y devuelve los datos', (
    tester,
  ) async {
    resultado = null;
    await abrirFormulario(tester);

    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();

    expect(resultado, isNull);
    expect(find.text('Ingresa el nombre.'), findsOneWidget);
    expect(find.text('Ingresa un número de contacto.'), findsOneWidget);
    expect(find.text('Selecciona un tipo de servicio.'), findsOneWidget);

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Andrés Vera');
    await tester.enterText(campos.at(2), '912345678');

    await tester.tap(find.byType(DropdownButtonFormField<TipoServicio>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricista').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();

    expect(resultado, isNotNull);
    expect(resultado!.nombre, 'Andrés Vera');
    expect(resultado!.telefono, isNotEmpty);
    expect(resultado!.tipo, TipoServicio.electricista);
  });
}
