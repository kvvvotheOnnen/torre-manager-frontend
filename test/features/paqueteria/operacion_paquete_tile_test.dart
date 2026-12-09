import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/services/exportador_operaciones_pdf_service.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/paqueteria/domain/entities/paquete.dart';
import 'package:torre_manager_frontend/features/paqueteria/presentation/widgets/operacion_paquete_tile.dart';

Paquete _paqueteRetirado() {
  return const Paquete(
    id: '10',
    descripcion: 'Caja MercadoLibre',
    remitente: 'Chilexpress',
    estado: 'retirado',
    fechaRecepcion: '2026-12-06 11:00:00',
    fechaRetiro: '2026-12-06 18:42:00',
    retiradoPorNombre: 'María Soto',
    unidadIdentificador: 'Depto 402',
    residenteNombre: 'María Soto',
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
    'OperacionPaqueteTile muestra descripción, remitente, fecha retiro, unidad/residente y quien retiró',
    (tester) async {
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var abierto = false;
      final paquete = _paqueteRetirado();

      await tester.pumpWidget(
        _app(
          child: OperacionPaqueteTile(
            paquete: paquete,
            onAbrir: () => abierto = true,
          ),
        ),
      );

      expect(find.text('Caja MercadoLibre · Chilexpress'), findsOneWidget);
      expect(find.text('Retirado'), findsOneWidget);
      expect(
        find.textContaining('06/12/2026 · 18:42', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Depto 402 · María Soto', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Retirado por: María Soto', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(OperacionPaqueteTile));
      await tester.pump();
      expect(abierto, isTrue);
    },
  );

  test('generarBytesPaquetesRetirados produce un documento PDF válido', () async {
    final bytes = await ExportadorOperacionesPdfService
        .generarBytesPaquetesRetirados(
          paquetes: [_paqueteRetirado()],
          filtroBusqueda: 'Depto 402',
          proyectoNombre: 'Torre Oriente',
        );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
  });
}
