const int montoMinimoMulta = 100;
const int montoMaximoMulta = 10000000;

String? validarMontoMulta(int? monto) {
  if (monto == null) {
    return 'Ingresa un monto válido.';
  }
  if (monto < montoMinimoMulta) {
    return 'La multa mínima es de \$100.';
  }
  if (monto > montoMaximoMulta) {
    return 'La multa máxima es de \$10.000.000.';
  }
  return null;
}
