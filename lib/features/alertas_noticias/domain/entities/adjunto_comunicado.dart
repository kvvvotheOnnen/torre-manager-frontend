import 'dart:typed_data';

class AdjuntoComunicado {
  const AdjuntoComunicado({required this.nombre, required this.bytes});

  final String nombre;
  final Uint8List bytes;
}
