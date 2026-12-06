import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/categoria_producto.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/condicion_producto.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/estado_publicacion.dart';
import 'package:torre_manager_frontend/features/marketplace/domain/entities/publicacion_marketplace.dart';
import 'package:torre_manager_frontend/features/marketplace/presentation/widgets/publicacion_card.dart';

const _tituloLargo =
    'Mesa de comedor de madera maciza de 2 metros con sillas incluidas';
const _descripcionLarga =
    'Mesa de 2 metros de largo y ancho, de madera maciza, en muy buen estado. '
    'Ideal para comedor, terraza o quincho. Se entrega desarmada y con las '
    'herramientas necesarias para armarla.';

PublicacionMarketplace _publicacion({
  required String id,
  required String titulo,
  required String descripcion,
  int precio = 32000,
  String? motivoEliminacion,
}) {
  return PublicacionMarketplace(
    id: id,
    titulo: titulo,
    descripcion: descripcion,
    precio: precio,
    categoria: CategoriaProducto.muebles,
    condicion: CondicionProducto.usado,
    estado: motivoEliminacion == null
        ? EstadoPublicacion.disponible
        : EstadoPublicacion.eliminada,
    fotoUrl: null,
    esMia: false,
    esFavorita: false,
    puedeEditar: false,
    puedeEliminar: false,
    puedeRetirar: false,
    puedeMarcarVendida: false,
    contactoDisponible: true,
    vendidoEn: null,
    motivoEliminacion: motivoEliminacion,
    eliminadoPorRol: null,
    eliminadoEn: null,
    motivoRechazo: null,
    rechazadoEn: null,
    creadoEn: null,
  );
}

Widget _card({
  required Key key,
  required PublicacionMarketplace publicacion,
  required VoidCallback onAbrir,
}) {
  return SizedBox(
    key: key,
    width: 360,
    height: 495,
    child: PublicacionCard(publicacion: publicacion, onAbrir: onAbrir),
  );
}

Widget _app({required Widget child}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('mantiene el mismo alto y recorta título y descripción', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final abiertas = <String>[];

    await tester.pumpWidget(
      _app(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _card(
              key: const ValueKey('larga'),
              publicacion: _publicacion(
                id: 'larga',
                titulo: _tituloLargo,
                descripcion: _descripcionLarga,
              ),
              onAbrir: () => abiertas.add('larga'),
            ),
            const SizedBox(width: 16),
            _card(
              key: const ValueKey('corta'),
              publicacion: _publicacion(
                id: 'corta',
                titulo: 'Lámpara',
                descripcion: 'Lámpara de pie con pantalla de tela.',
              ),
              onAbrir: () => abiertas.add('corta'),
            ),
          ],
        ),
      ),
    );

    final larga = find.byKey(const ValueKey('larga'));
    final corta = find.byKey(const ValueKey('corta'));

    expect(tester.getSize(larga), tester.getSize(corta));
    expect(tester.getSize(larga).height, 495);

    final titulo = tester.widget<Text>(find.text(_tituloLargo));
    expect(titulo.maxLines, 2);
    expect(titulo.overflow, TextOverflow.ellipsis);

    final descripcion = tester.widget<Text>(find.text(_descripcionLarga));
    expect(descripcion.maxLines, 2);
    expect(descripcion.overflow, TextOverflow.ellipsis);

    expect(tester.takeException(), isNull);

    await tester.tap(larga);
    await tester.pump();

    expect(abiertas, ['larga']);
  });

  testWidgets('el motivo de eliminación no cambia el alto de la tarjeta', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const motivo =
        'La publicación fue retirada por el administrador porque no cumple '
        'con las normas del marketplace.';

    await tester.pumpWidget(
      _app(
        child: _card(
          key: const ValueKey('eliminada'),
          publicacion: _publicacion(
            id: 'eliminada',
            titulo: 'Mesa',
            descripcion: _descripcionLarga,
            motivoEliminacion: motivo,
          ),
          onAbrir: () {},
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const ValueKey('eliminada'))).height, 495);
    expect(tester.takeException(), isNull);

    final motivoTexto = tester.widget<Text>(find.text('Motivo: $motivo'));
    expect(motivoTexto.maxLines, 1);
    expect(motivoTexto.overflow, TextOverflow.ellipsis);
  });

  testWidgets('muestra Gratis cuando el precio es 0', (tester) async {
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        child: _card(
          key: const ValueKey('gratis'),
          publicacion: _publicacion(
            id: 'gratis',
            titulo: 'Mesa',
            descripcion: 'Mesa de madera.',
            precio: 0,
          ),
          onAbrir: () {},
        ),
      ),
    );

    expect(find.text('Gratis'), findsOneWidget);
    expect(find.text('\$0'), findsNothing);
  });
}
