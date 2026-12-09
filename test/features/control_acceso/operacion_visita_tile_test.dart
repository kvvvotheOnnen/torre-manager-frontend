import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/services/exportador_operaciones_pdf_service.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/estado_visita.dart';
import 'package:torre_manager_frontend/features/control_acceso/domain/entities/visita.dart';
import 'package:torre_manager_frontend/features/control_acceso/presentation/widgets/operacion_visita_tile.dart';

Visita _visitaPasada({EstadoVisita estado = EstadoVisita.finalizada}) {
  return Visita(
    id: 'v-1',
    proyectoId: 'p-1',
    unidadPrincipalId: 'u-1',
    unidadIdentificador: 'Depto 402',
    usuarioId: 'usr-1',
    usuarioNombre: 'María Soto',
    origen: 'residente',
    nombreVisitante: 'Camila Rojas',
    documento: '17.445.901-2',
    telefono: '+56912345678',
    cantidadPersonas: 2,
    fecha: DateTime(2026, 12, 6),
    horaDesde: '15:00',
    horaHasta: '19:30',
    requiereEstacionamiento: true,
    patente: 'LKPW-42',
    notas: 'Reunión familiar',
    estado: estado,
    estadoEtiqueta: estado.etiqueta,
    esPropia: false,
    puedeCancelar: false,
    creadoEn: DateTime(2026, 12, 5),
  );
}

Widget _app({required Widget child, double width = 380}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'OperacionVisitaTile muestra visitante, estado, fecha/horario, unidad/residente, patente y nota',
    (tester) async {
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var abierta = false;
      final visita = _visitaPasada();

      await tester.pumpWidget(
        _app(
          child: OperacionVisitaTile(
            visita: visita,
            onAbrir: () => abierta = true,
          ),
        ),
      );

      expect(
        find.text('Camila Rojas · 17.445.901-2 · (2 personas)'),
        findsOneWidget,
      );
      expect(find.text('Finalizada'), findsOneWidget);
      expect(
        find.textContaining('06/12/2026 · 15:00 - 19:30', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Depto 402 · María Soto', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Patente: LKPW-42', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Nota: Reunión familiar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(OperacionVisitaTile));
      await tester.pump();
      expect(abierta, isTrue);
    },
  );

  test('generarBytesVisitasPasadas produce un documento PDF válido', () async {
    final bytes = await ExportadorOperacionesPdfService.generarBytesVisitasPasadas(
      visitas: [
        _visitaPasada(estado: EstadoVisita.finalizada),
        _visitaPasada(estado: EstadoVisita.vencida),
        _visitaPasada(estado: EstadoVisita.cancelada),
      ],
      filtroBusqueda: 'Camila',
      filtroEstado: 'Todos los estados',
      proyectoNombre: 'Torre Oriente',
    );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
  });
}
