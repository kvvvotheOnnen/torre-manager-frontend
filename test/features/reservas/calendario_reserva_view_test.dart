import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/reservas/domain/entities/bloqueo_reserva.dart';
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
      DiaCalendario(
        fecha: DateTime(2026, 12, 16),
        estado: EstadoDia.bloqueado,
        esPropia: false,
        reserva: null,
        bloqueo: BloqueoReserva(
          id: 'bloqueo-1',
          espacioId: 'espacio-1',
          espacioNombre: 'Quincho',
          fecha: DateTime(2026, 12, 16),
          motivo: 'Mantenimiento',
          activo: true,
          creadoPorNombre: 'Administrador',
          creadoEn: DateTime(2026, 12, 10),
          desbloqueadoPorNombre: null,
          desbloqueadoEn: null,
        ),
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

Future<void> _montarAdmin(
  WidgetTester tester, {
  required ValueChanged<DateTime> onBloquear,
  required ValueChanged<DiaCalendario> onDesbloquear,
}) async {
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
            puedeSolicitar: false,
            modoBloqueo: true,
            onMesMovido: (_) {},
            onPeriodoCambiado: (_, _) {},
            onDiaDisponible: (_) {},
            onDiaReservado: (_) {},
            onDiaBloquear: onBloquear,
            onDiaDesbloquear: onDesbloquear,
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

    await tester.tap(find.text('16'));
    await tester.pump();
    expect(seleccionada, isNull);
    expect(find.text('Bloqueado'), findsNothing);

    await tester.tap(find.text('15'));
    await tester.pump();
    expect(seleccionada, DateTime(2026, 12, 15));
  });

  testWidgets('en modo bloqueo, disponible bloquea y bloqueado desbloquea', (
    tester,
  ) async {
    DateTime? fechaABloquear;
    DiaCalendario? diaADesbloquear;

    await _montarAdmin(
      tester,
      onBloquear: (fecha) => fechaABloquear = fecha,
      onDesbloquear: (dia) => diaADesbloquear = dia,
    );

    expect(find.text('Bloqueado'), findsOneWidget);

    await tester.tap(find.text('15'));
    await tester.pump();
    expect(fechaABloquear, DateTime(2026, 12, 15));

    await tester.tap(find.text('16'));
    await tester.pump();
    expect(diaADesbloquear?.fecha, DateTime(2026, 12, 16));
  });
}
