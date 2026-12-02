import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/tipo_comunicado.dart';

Color colorTipoComunicado(BuildContext context, TipoComunicado tipo) {
  return tipo.esAlerta
      ? context.palette.danger
      : context.palette.primary;
}

Color colorCategoriaComunicado(
  BuildContext context,
  CategoriaComunicado categoria,
) {
  final p = context.palette;
  return switch (categoria) {
    CategoriaComunicado.comunidad => p.primary,
    CategoriaComunicado.mantenimiento => p.accent,
    CategoriaComunicado.seguridad => p.danger,
  };
}

IconData iconoCategoriaComunicado(CategoriaComunicado categoria) {
  return switch (categoria) {
    CategoriaComunicado.comunidad => Icons.groups_outlined,
    CategoriaComunicado.mantenimiento => Icons.build_outlined,
    CategoriaComunicado.seguridad => Icons.shield_outlined,
  };
}

Color colorEstadoComunicado(
  BuildContext context,
  EstadoComunicado estado,
) {
  final p = context.palette;
  return switch (estado) {
    EstadoComunicado.activa => p.danger,
    EstadoComunicado.publicada => p.success,
    EstadoComunicado.resuelta => p.inkMuted,
  };
}
