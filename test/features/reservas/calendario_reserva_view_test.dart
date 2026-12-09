import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/espacio_reservable.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/estado_dia.dart';
import 'package:torre_manager_frontend/features/reservas/presentation/widgets/calendario_reserva_view.dart';

const _quincho = EspacioReservable(
  id: 'espacio-1',
  nombre: 'Quincho',
  descripcion: 'Espacio común',
  capacidad: 25,
  precioReferencia: 25000,
  requiereAprobacion: true,
  diasAnticipacion: 30,
  imagen: null,
  atributos: {},
);

CalendarioEspacio _calendario() {
  return CalendarioEspacio(
    espacio: _quincho,
    anio: 2026,
    mes: 12,
    dias: [
      DiaCalendario(
        fecha: DateTime(2026, 12, 14),
        estado: EstadoDia.pasado,
        esPropia: false,
        reserva: null,
      ),
      DiaCalendario(
        fecha: DateTime(2026, 12, 15),
        estado: EstadoDia.disponible,
        esPropia: false,
        reserva: null,
      ),
    ],
  );
}

Future<void> _montar(WidgetTester tester, ValueChanged<DateTime> onDisponible) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: CalendarioReservaView(
            calendario: _calendario(),
            espacios: const [_quincho],
            anio: 2026,
            mes: 12,
            cargando: false,
            puedeSolicitar: true,
            onMesMovido: (_) {},
            onPeriodoCambiado: (_, _) {},
            onDiaDisponible: onDisponible,
            onDiaReservado: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('mapea el estado pasado desde el backend', () {
    expect(EstadoDia.desde('pasado'), EstadoDia.pasado);
    expect(EstadoDia.pasado.etiqueta, 'No disponible');
  });

  testWidgets('un día pasado no se puede seleccionar y hoy sí', (tester) async {
    DateTime? seleccionada;
    await _montar(tester, (fecha) => seleccionada = fecha);

    expect(find.text('Pasado'), findsNothing);

    await tester.tap(find.text('14'));
    await tester.pump();
    expect(seleccionada, isNull);

    await tester.tap(find.text('15'));
    await tester.pump();
    expect(seleccionada, DateTime(2026, 12, 15));
  });
}
