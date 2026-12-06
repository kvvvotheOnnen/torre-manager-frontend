import '../../../../core/utils/formato_moneda.dart';

/// Texto de precio que se muestra en las publicaciones del marketplace.
String textoPrecioPublicacion(int precio) {
  return precio == 0 ? 'Gratis' : formatearPrecio(precio);
}
