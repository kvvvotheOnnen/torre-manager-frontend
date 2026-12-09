import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/services/exportador_operaciones_pdf_service.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/core/utils/formato_moneda.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/categoria_producto.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/condicion_producto.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/estado_publicacion.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/publicacion_marketplace.dart';
import 'package:torre_manager_frontend/features/marketplace/presentation/widgets/operacion_publicacion_tile.dart';

const _descripcion =
    'Descripción extensa que solo debe verse al abrir el detalle.';
const _motivo = 'La publicación incumple las normas del condominio.';

PublicacionMarketplace _publicacion({EstadoPublicacion? estado}) {
  return PublicacionMarketplace(
    id: '1',
    titulo: 'Mesa de comedor',
    descripcion: _descripcion,
    precio: 32000,
    categoria: CategoriaProducto.muebles,
    condicion: CondicionProducto.usado,
    estado: estado ?? EstadoPublicacion.eliminada,
    fotoUrl: 'https://example.com/foto.jpg',
    esMia: true,
    esFavorita: false,
    puedeEditar: false,
    puedeEliminar: false,
    puedeRetirar: false,
    puedeMarcarVendida: false,
    contactoDisponible: false,
    vendidoEn: null,
    motivoEliminacion: _motivo,
    eliminadoPorRol: 'administrador',
    eliminadoEn: DateTime.utc(2026, 12, 1),
    motivoRechazo: null,
    rechazadoEn: null,
    creadoEn: DateTime.utc(2026, 11, 20),
  );
}

Widget _app({required Widget child, double width = 360}) {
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
    'muestra descripción, estado, fecha, categoría, precio y motivo',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final publicacion = _publicacion();
      var abierta = false;

      await tester.pumpWidget(
        _app(
          child: OperacionPublicacionTile(
            publicacion: publicacion,
            onAbrir: () => abierta = true,
          ),
        ),
      );

      expect(find.text(publicacion.titulo), findsOneWidget);
      expect(find.text(publicacion.estado.etiqueta), findsOneWidget);
      expect(find.text(_descripcion), findsOneWidget);
      expect(find.textContaining(_motivo), findsOneWidget);
      expect(
        find.textContaining(
          formatearFecha(publicacion.fechaOperacion),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          formatearPrecio(publicacion.precio),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(publicacion.categoria.etiqueta, findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(OperacionPublicacionTile));
      await tester.pump();

      expect(abierta, isTrue);
    },
  );

  testWidgets('se adapta al ancho amplio sin desbordarse', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        width: 1000,
        child: OperacionPublicacionTile(
          publicacion: _publicacion(estado: EstadoPublicacion.vendida),
          onAbrir: () {},
        ),
      ),
    );

    expect(find.text(EstadoPublicacion.vendida.etiqueta), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('generarBytesOperacionesMarketplace produce un documento PDF válido', () async {
    final bytes =
        await ExportadorOperacionesPdfService.generarBytesOperacionesMarketplace(
          publicaciones: [
            _publicacion(estado: EstadoPublicacion.eliminada),
            _publicacion(estado: EstadoPublicacion.vendida),
          ],
          filtroBusqueda: 'Mesa',
          filtroCategoria: 'Muebles',
          proyectoNombre: 'Torre Oriente',
        );

    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.sublist(0, 4)), '%PDF');
  });
}
