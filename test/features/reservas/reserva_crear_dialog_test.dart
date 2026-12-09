import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/espacio_reservable.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/reserva_crear_dialog.dart';

const _quincho = EspacioReservable(
  id: 'espacio-1',
  nombre: 'Quincho',
  descripcion: 'Espacio común',
  capacidad: 25,
  precioReferencia: 25000,
  requiereAprobacion: true,
  diasAnticipacion: 1,
  imagen: null,
  atributos: {},
);

const _unidad1 = UnidadReservable(
  id: 'unidad-1',
  identificador: 'Edificio-801',
);

const _unidad2 = UnidadReservable(
  id: 'unidad-2',
  identificador: 'Edificio-802',
);

class _DialogoHost extends StatefulWidget {
  const _DialogoHost({required this.unidades});

  final List<UnidadReservable> unidades;

  @override
  State<_DialogoHost> createState() => _DialogoHostState();
}

class _DialogoHostState extends State<_DialogoHost> {
  DatosNuevaReserva? resultado;

  Future<void> _abrir() async {
    final datos = await ReservaCrearDialog.mostrar(
      context,
      espacio: _quincho,
      fecha: DateTime(2026, 12, 24),
      unidades: widget.unidades,
      nombreUsuario: 'Ana Pérez',
    );
    if (!mounted) return;
    setState(() => resultado = datos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: _abrir,
          child: const Text('Abrir diálogo'),
        ),
      ),
    );
  }
}

Future<_DialogoHostState> _abrirDialogo(
  WidgetTester tester, {
  required List<UnidadReservable> unidades,
}) async {
  tester.view.physicalSize = const Size(1000, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: _DialogoHost(unidades: unidades)));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Abrir diálogo'));
  await tester.pumpAndSettle();

  return tester.state<_DialogoHostState>(find.byType(_DialogoHost));
}

Future<void> _enviar(WidgetTester tester) async {
  final boton = find.text('Enviar solicitud');
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('autoselecciona la única unidad y envía los datos', (
    tester,
  ) async {
    await _abrirDialogo(tester, unidades: const [_unidad1]);

    final dropdown = tester.widget<DropdownButtonFormField<UnidadReservable>>(
      find.byType(DropdownButtonFormField<UnidadReservable>),
    );
    expect(dropdown.initialValue, _unidad1);
    expect(find.text('La reserva cubre el día completo.'), findsOneWidget);
    expect(find.text('Máximo: 25 personas.'), findsOneWidget);
    expect(find.text('Acepto las condiciones de reserva.'), findsOneWidget);
    expect(find.text('Leer términos y condiciones'), findsNothing);
    expect(
      find.text('Acepto los términos y condiciones de la reserva.'),
      findsNothing,
    );

    await tester.enterText(
      find.byType(TextFormField).last,
      'Cumpleaños familiar',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await _enviar(tester);

    final host = tester.state<_DialogoHostState>(find.byType(_DialogoHost));
    expect(host.resultado, isNotNull);
    expect(host.resultado!.unidadPrincipalId, _unidad1.id);
    expect(host.resultado!.cantidadPersonas, 1);
    expect(host.resultado!.motivo, 'Cumpleaños familiar');
    expect(host.resultado!.nombreResponsable, 'Ana Pérez');
    expect(host.resultado!.aceptaTerminos, isTrue);
    expect(find.text('Reservar Quincho'), findsNothing);
  });

  testWidgets('no autoselecciona cuando hay varias unidades', (tester) async {
    await _abrirDialogo(tester, unidades: const [_unidad1, _unidad2]);

    final dropdown = tester.widget<DropdownButtonFormField<UnidadReservable>>(
      find.byType(DropdownButtonFormField<UnidadReservable>),
    );
    expect(dropdown.initialValue, isNull);

    await tester.enterText(
      find.byType(TextFormField).last,
      'Cumpleaños familiar',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await _enviar(tester);

    expect(find.text('Selecciona una unidad.'), findsOneWidget);
  });

  testWidgets('advierte la capacidad mientras se escribe', (tester) async {
    await _abrirDialogo(tester, unidades: const [_unidad1]);

    await tester.enterText(find.byType(TextFormField).first, '26');
    await tester.pump();

    expect(find.text('La capacidad máxima es 25.'), findsOneWidget);
  });

  testWidgets('rechaza una cantidad mayor a la capacidad al enviar', (
    tester,
  ) async {
    await _abrirDialogo(tester, unidades: const [_unidad1]);

    await tester.enterText(find.byType(TextFormField).first, '26');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Cumpleaños familiar',
    );
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await _enviar(tester);

    expect(find.text('La capacidad máxima es 25.'), findsOneWidget);
    final host = tester.state<_DialogoHostState>(find.byType(_DialogoHost));
    expect(host.resultado, isNull);
  });

  testWidgets('exige aceptar las condiciones de reserva', (tester) async {
    await _abrirDialogo(tester, unidades: const [_unidad1]);

    await tester.enterText(
      find.byType(TextFormField).last,
      'Cumpleaños familiar',
    );
    await _enviar(tester);

    expect(
      find.text('Debes aceptar las condiciones de reserva.'),
      findsOneWidget,
    );
    final host = tester.state<_DialogoHostState>(find.byType(_DialogoHost));
    expect(host.resultado, isNull);
  });
}
