import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/widgets/selector_foto.dart';
import 'package:torre_manager_frontend/features/marketplace/presentation/widgets/publicacion_form_dialog.dart';

class _DialogoHost extends StatefulWidget {
  const _DialogoHost();

  @override
  State<_DialogoHost> createState() => _DialogoHostState();
}

class _DialogoHostState extends State<_DialogoHost> {
  DatosPublicacion? resultado;

  Future<void> _abrir() async {
    final datos = await PublicacionFormDialog.mostrar(context);
    if (!mounted) return;
    setState(() => resultado = datos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: _abrir,
          child: const Text('Abrir formulario'),
        ),
      ),
    );
  }
}

Future<void> _abrirFormulario(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.dark(), home: const _DialogoHost()),
  );
  await tester.tap(find.text('Abrir formulario'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el selector de foto arriba y sin el bloque anterior', (
    tester,
  ) async {
    await _abrirFormulario(tester);

    expect(find.byType(SelectorFoto), findsOneWidget);
    expect(find.text('Agregar foto (opcional)'), findsOneWidget);
    expect(find.text('Imagen (opcional)'), findsNothing);
    expect(find.text('Sin imagen'), findsNothing);
    expect(find.text('Seleccionar imagen'), findsNothing);
    expect(
      find.text('Si dejas 0 la publicación mostrará Gratis.'),
      findsOneWidget,
    );

    final selector = tester.getTopLeft(find.byType(SelectorFoto));
    final nombre = tester.getTopLeft(find.text('Nombre del artículo'));
    expect(selector.dy, lessThan(nombre.dy));
  });

  testWidgets('valida los campos obligatorios al publicar vacío', (
    tester,
  ) async {
    await _abrirFormulario(tester);

    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa el nombre del artículo.'), findsOneWidget);
    expect(find.text('Ingresa una descripción.'), findsOneWidget);
    expect(find.text('Ingresa el precio.'), findsOneWidget);

    final host = tester.state<_DialogoHostState>(find.byType(_DialogoHost));
    expect(host.resultado, isNull);
  });

  testWidgets('publica sin foto y devuelve los datos del formulario', (
    tester,
  ) async {
    await _abrirFormulario(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Silla');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Silla de madera en buen estado.',
    );
    final campoPrecio = find.byType(TextFormField).at(2);
    await tester.enterText(campoPrecio, '25000');
    expect(
      tester.widget<TextFormField>(campoPrecio).controller!.text,
      '25.000',
    );
    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();

    final host = tester.state<_DialogoHostState>(find.byType(_DialogoHost));
    expect(host.resultado, isNotNull);
    expect(host.resultado!.titulo, 'Silla');
    expect(host.resultado!.descripcion, 'Silla de madera en buen estado.');
    expect(host.resultado!.precio, 25000);
    expect(host.resultado!.foto, isNull);
    expect(find.text('Nueva publicación'), findsNothing);
  });
}
