import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';

/// Módulos exclusivos del rol superadmin.
///
/// Es la única fuente de verdad para el sidebar del dashboard y de las
/// pantallas hijas. Agregar un módulo aquí lo muestra automáticamente en
/// todos los shells; la pantalla y su ruta se agregan por separado.
class SuperadminModulo {
  const SuperadminModulo({
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.ruta,
  });

  final String titulo;
  final String descripcion;
  final IconData icono;
  final String ruta;
}

const SuperadminModulo _gestionProyectos = SuperadminModulo(
  titulo: 'Gestión de Proyectos',
  descripcion:
      'Crea recintos con su estructura (torres, casas, edificios), '
      'módulos y administradores',
  icono: Icons.apartment,
  ruta: AppRoutes.superadminProyectos,
);

const SuperadminModulo _gestionAdministradores = SuperadminModulo(
  titulo: 'Administradores',
  descripcion: 'Crea y lista las cuentas administradoras de recintos',
  icono: Icons.manage_accounts,
  ruta: AppRoutes.superadminAdministradores,
);

const List<SuperadminModulo> superadminModulos = [
  _gestionProyectos,
  _gestionAdministradores,
];
