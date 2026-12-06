import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/widgets/selector_foto.dart';

void main() {
  final imagenPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );

  Widget envolver(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }

  testWidgets('muestra el estado vacío y permite seleccionar', (tester) async {
    var seleccionar = 0;

    await tester.pumpWidget(
      envolver(SelectorFoto(onSeleccionar: () => seleccionar++)),
    );

    expect(find.text('Agregar foto (opcional)'), findsOneWidget);
    expect(find.byIcon(Icons.add_photo_alternate_outlined), findsOneWidget);
    expect(tester.getSize(find.byType(SelectorFoto)).height, 300);

    await tester.tap(find.text('Agregar foto (opcional)'));
    expect(seleccionar, 1);
  });

  testWidgets('muestra la imagen y permite cambiarla o quitarla', (
    tester,
  ) async {
    var seleccionar = 0;
    var quitar = 0;

    await tester.pumpWidget(
      envolver(
        SelectorFoto(
          bytes: Uint8List.fromList(imagenPng),
          onSeleccionar: () => seleccionar++,
          onQuitar: () => quitar++,
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
    expect(find.text('Cambiar'), findsOneWidget);
    expect(find.byTooltip('Quitar foto'), findsOneWidget);

    await tester.tap(find.text('Cambiar'));
    expect(seleccionar, 1);

    await tester.tap(find.byTooltip('Quitar foto'));
    expect(quitar, 1);
  });

  testWidgets('respeta una altura personalizada', (tester) async {
    await tester.pumpWidget(
      envolver(SelectorFoto(altura: 220, onSeleccionar: () {})),
    );

    expect(tester.getSize(find.byType(SelectorFoto)).height, 220);
  });

  testWidgets('permite ver la imagen completa con fondo desenfocado', (
    tester,
  ) async {
    await tester.pumpWidget(
      envolver(
        SelectorFoto(
          bytes: Uint8List.fromList(imagenPng),
          ajuste: BoxFit.contain,
          fondoDesenfocado: true,
          onSeleccionar: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(ImageFiltered), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));

    final imagenes = tester.widgetList<Image>(find.byType(Image)).toList();
    expect(imagenes.first.fit, BoxFit.cover);
    expect(imagenes.last.fit, BoxFit.contain);
  });
}
