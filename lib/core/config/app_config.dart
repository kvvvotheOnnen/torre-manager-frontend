class AppConfig {
  const AppConfig._();

  /// URL base de la API.
  ///
  /// Puede sobreescribirse en tiempo de compilación:
  /// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000`
  ///
  /// El valor por defecto `10.0.2.2` apunta al host desde el emulador de
  /// Android. En iOS/Web usar `http://localhost:8000`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static const String loginPath = '/api/login';
  static const String logoutPath = '/api/logout';
  static const String userPath = '/api/user';
  static const String misUnidadesPath = '/api/mis-unidades';
  static const String infraestructuraBasePath = '/api/infraestructura';
  static const String infraestructuraProyectoPath =
      '$infraestructuraBasePath/proyecto';
  static const String infraestructuraProyectosPath =
      '$infraestructuraBasePath/proyectos';
  static const String infraestructuraAgrupacionesPath =
      '$infraestructuraBasePath/agrupaciones';
  static const String infraestructuraUnidadesAccesoriasPath =
      '$infraestructuraBasePath/unidades-accesorias';
  static const String infraestructuraUnidadesAccesoriasLotePath =
      '$infraestructuraBasePath/unidades-accesorias/lote';
  static const String infraestructuraArbolPath =
      '$infraestructuraBasePath/arbol';
  static const String infraestructuraVistaPreviaPath =
      '$infraestructuraBasePath/vista-previa-identificaciones';
  static const String superadminProyectosPath = '/api/superadmin/proyectos';
  static const String superadminProyectosBorradorPath =
      '$superadminProyectosPath/borrador';
  static String superadminProyectoPath(String id) =>
      '$superadminProyectosPath/${Uri.encodeComponent(id)}';
  static String superadminProyectoBorradorPath(String id) =>
      '${superadminProyectoPath(id)}/borrador';
  static const String superadminAdministradoresPath =
      '/api/superadmin/administradores';
  static const String misProyectosPath = '/api/mis-proyectos';
  static const String dashboardModulosPath = '/api/dashboard/modulos';
  static const String dashboardFuncionesPath = '/api/dashboard/funciones';
  static const String dashboardMetricasPath = '/api/dashboard/metricas';
  static const String dashboardResidentePath = '/api/dashboard/residente';
  static const String adminConserjesPath = '/api/admin/conserjes';
  static const String adminConserjesVincularPath =
      '$adminConserjesPath/vincular';
  static String adminConserjeEstadoPath(String id) =>
      '$adminConserjesPath/${Uri.encodeComponent(id)}/estado';
  static const String notificacionesPath = '/api/notificaciones';
  static const String notificacionesNoLeidasPath =
      '$notificacionesPath/no-leidas';
  static const String notificacionesLeerTodasPath =
      '$notificacionesPath/leer-todas';
  static String notificacionLeerPath(String id) =>
      '$notificacionesPath/${Uri.encodeComponent(id)}/leer';
  static const String serviciosPath = '/api/servicios';
  static String servicioPath(String id) =>
      '$serviciosPath/${Uri.encodeComponent(id)}';
  static const String empleadosPath = '/api/empleados';
  static const String empleadosHistorialPath = '$empleadosPath/historial';
  static String empleadoPath(String id) =>
      '$empleadosPath/${Uri.encodeComponent(id)}';
  static String empleadoSueldoPath(String id) => '${empleadoPath(id)}/sueldo';
  static const String marketplaceBasePath = '/api/marketplace';
  static const String marketplacePublicacionesPath =
      '$marketplaceBasePath/publicaciones';
  static const String marketplaceMisPublicacionesPath =
      '$marketplaceBasePath/mis-publicaciones';
  static const String marketplaceHistorialPath =
      '$marketplaceBasePath/historial';
  static const String marketplaceOperacionesPath =
      '$marketplaceBasePath/operaciones';
  static const String marketplaceFavoritosPath =
      '$marketplaceBasePath/favoritos';
  static String marketplacePublicacionPath(String id) =>
      '$marketplacePublicacionesPath/${Uri.encodeComponent(id)}';
  static String marketplaceRetirarPath(String id) =>
      '${marketplacePublicacionPath(id)}/retirar';
  static String marketplaceVenderPath(String id) =>
      '${marketplacePublicacionPath(id)}/vender';
  static String marketplaceFavoritoPath(String id) =>
      '${marketplacePublicacionPath(id)}/favorito';
  static const String marketplaceSolicitudesPath =
      '$marketplaceBasePath/solicitudes';
  static String marketplaceAprobarPath(String id) =>
      '${marketplacePublicacionPath(id)}/aprobar';
  static String marketplaceRechazarPath(String id) =>
      '${marketplacePublicacionPath(id)}/rechazar';
  static const String reservasBasePath = '/api/reservas';
  static const String reservasEspaciosPath = '$reservasBasePath/espacios';
  static String reservasCalendarioPath(String espacioId) =>
      '$reservasEspaciosPath/${Uri.encodeComponent(espacioId)}/calendario';
  static String reservaPrecioReferenciaPath(String espacioId) =>
      '$reservasEspaciosPath/${Uri.encodeComponent(espacioId)}/precio-referencia';
  static const String reservasMisUnidadesPath =
      '$reservasBasePath/mis-unidades';
  static const String reservasMisReservasPath =
      '$reservasBasePath/mis-reservas';
  static const String reservasTerminosPath = '$reservasBasePath/terminos';
  static const String reservasBloqueosPath = '$reservasBasePath/bloqueos';
  static String reservaDesbloquearPath(String id) =>
      '$reservasBloqueosPath/${Uri.encodeComponent(id)}/desbloquear';
  static String reservaAprobarPath(String id) =>
      '$reservasBasePath/${Uri.encodeComponent(id)}/aprobar';
  static String reservaRechazarPath(String id) =>
      '$reservasBasePath/${Uri.encodeComponent(id)}/rechazar';
  static String reservaCancelarPath(String id) =>
      '$reservasBasePath/${Uri.encodeComponent(id)}/cancelar';
  static String reservaPagarPath(String id) =>
      '$reservasBasePath/${Uri.encodeComponent(id)}/pagar';
  static const String controlAccesoBasePath = '/api/control-acceso';
  static const String controlAccesoMisVisitasPath =
      '$controlAccesoBasePath/mis-visitas';
  static const String controlAccesoVisitasEsperadasPath =
      '$controlAccesoBasePath/visitas-esperadas';
  static const String controlAccesoUnidadesPath =
      '$controlAccesoBasePath/unidades';
  static const String controlAccesoBitacoraPath =
      '$controlAccesoBasePath/bitacora';
  static const String controlAccesoEstacionamientosPath =
      '$controlAccesoBasePath/estacionamientos';
  static const String controlAccesoConfiguracionPath =
      '$controlAccesoBasePath/configuracion';
  static const String controlAccesoAccesosPath =
      '$controlAccesoBasePath/accesos';
  static String controlAccesoCancelarVisitaPath(String id) =>
      '$controlAccesoMisVisitasPath/${Uri.encodeComponent(id)}/cancelar';
  static String controlAccesoSalidaPath(String id) =>
      '$controlAccesoAccesosPath/${Uri.encodeComponent(id)}/salida';

  static const String comunicadosBasePath = '/api/comunicados';
  static const String comunicadosActivosPath = '$comunicadosBasePath/activos';
  static const String comunicadosNoticiasPath = '$comunicadosBasePath/noticias';
  static const String comunicadosAdminPath = '/api/admin/comunicados';
  static const String comunicadosHistorialPath =
      '$comunicadosAdminPath/historial';
  static String comunicadoResolverPath(String id) =>
      '$comunicadosAdminPath/${Uri.encodeComponent(id)}/resolver';
  static String comunicadoEliminarPath(String id) =>
      '$comunicadosAdminPath/${Uri.encodeComponent(id)}';
  static const String residenteMiInformacionPath =
      '/api/residente/mi-informacion';
  static const String residenteAsistenteConsultasPath =
      '/api/residente/asistente/consultas';
  static const String asistenteAdminDocumentoPath =
      '/api/admin/asistente/documento';
  static const String solicitudesResidentesPath =
      '/api/admin/solicitudes-residentes';
  static const String solicitudesResidentesHistorialPath =
      '$solicitudesResidentesPath/historial';
  static String solicitudResidentePath(String id) =>
      '$solicitudesResidentesPath/${Uri.encodeComponent(id)}';
  static String solicitudResidenteAprobarPath(String id) =>
      '${solicitudResidentePath(id)}/aprobar';
  static String solicitudResidenteRechazarPath(String id) =>
      '${solicitudResidentePath(id)}/rechazar';
  static const String misSolicitudesResidentesPath =
      '/api/mis-solicitudes-residentes';
  static const String votacionesPath = '/api/votaciones';
  static String votacionVotoPath(String id) =>
      '$votacionesPath/${Uri.encodeComponent(id)}/voto';
  static const String gastosComunesAdminBasePath = '/api/admin/gastos-comunes';
  static const String gastosComunesConfiguracionPath =
      '$gastosComunesAdminBasePath/configuracion';
  static const String gastosComunesHistorialPath =
      '$gastosComunesAdminBasePath/historial';
  static const String gastosComunesMetricasPath =
      '$gastosComunesAdminBasePath/metricas';
  static String gastosComunesPeriodoPath(String periodo) =>
      '$gastosComunesAdminBasePath/periodos/${Uri.encodeComponent(periodo)}';
  static String gastosComunesGenerarPath(String periodo) =>
      '${gastosComunesPeriodoPath(periodo)}/generar';
  static const String gastosComunesBoletasPath =
      '/api/residente/gastos-comunes/boletas';
  static const String gastosComunesEstadoCuentaPath =
      '/api/residente/gastos-comunes/estado-cuenta';
  static String gastosComunesPagarPath(String boletaId) =>
      '$gastosComunesBoletasPath/${Uri.encodeComponent(boletaId)}/pagar';
  static const String gastosComunesPagosAdminPath =
      '$gastosComunesAdminBasePath/pagos';
  static const String gastosComunesUnidadesMultaPath =
      '$gastosComunesAdminBasePath/unidades';
  static const String gastosComunesMultasPath =
      '$gastosComunesAdminBasePath/multas';
  static const String gastosComunesHistorialMultasPath =
      '$gastosComunesMultasPath/historial';
  static String gastosComunesMultaPath(String multaId) =>
      '$gastosComunesMultasPath/${Uri.encodeComponent(multaId)}';

  static const String reportesDiariosBasePath = '/api/admin/reportes-diarios';
  static String reporteDiarioGenerarPath(String fecha) =>
      '$reportesDiariosBasePath/${Uri.encodeComponent(fecha)}/generar';
  static String reporteDiarioVistaPreviaPath(String fecha) =>
      '$reportesDiariosBasePath/${Uri.encodeComponent(fecha)}/vista-previa';
  static String reportePagosGastoComunPath(String periodo) =>
      '/api/admin/reportes/gastos-comunes/${Uri.encodeComponent(periodo)}/pdf';
  static const String reportesPagosGuardadosPath =
      '/api/admin/reportes/gastos-comunes/guardados';
  static const String reportesUnidadesGastoComunPath =
      '/api/admin/reportes/gastos-comunes/unidades';
  static String historialGastoComunUnidadPath(String unidadId) =>
      '$reportesUnidadesGastoComunPath/${Uri.encodeComponent(unidadId)}/historial-pdf';
  static String reportePagosGuardadoDescargarPath(String tipo, String clave) =>
      '$reportesPagosGuardadosPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/descargar';
  static String reporteDiarioDescargarPath(String fecha) =>
      '$reportesDiariosBasePath/${Uri.encodeComponent(fecha)}/descargar';
  static const String reportesDiariosPath = reportesDiariosBasePath;

  static const String historialPaqueteriaPath =
      '/api/admin/paqueteria/historial';
  static const String historialPaqueteriaVistaPreviaPath =
      '$historialPaqueteriaPath/vista-previa';
  static String historialPaqueteriaDescargarPath(String tipo, String clave) =>
      '$historialPaqueteriaPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/descargar';
  static String historialPaqueteriaRecuperarPath(String tipo, String clave) =>
      '$historialPaqueteriaPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/recuperar';

  static const String historialPdfSolicitudesPath =
      '/api/admin/solicitudes-residentes/historial-pdf';
  static const String historialPdfSolicitudesVistaPreviaPath =
      '$historialPdfSolicitudesPath/vista-previa';
  static String historialPdfSolicitudesDescargarPath(
    String tipo,
    String clave,
  ) =>
      '$historialPdfSolicitudesPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/descargar';
  static String historialPdfSolicitudesRecuperarPath(
    String tipo,
    String clave,
  ) =>
      '$historialPdfSolicitudesPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/recuperar';
  static const String historialQuinchoPath =
      '/api/admin/reservas/historial-pdf';
  static const String historialQuinchoVistaPreviaPath =
      '$historialQuinchoPath/vista-previa';
  static String historialQuinchoDescargarPath(String tipo, String clave) =>
      '$historialQuinchoPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/descargar';
  static String historialQuinchoRecuperarPath(String tipo, String clave) =>
      '$historialQuinchoPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/recuperar';

  static const String cambioUnidadBasePath = '/api/admin/cambio-unidad';
  static const String historialCambioUnidadPath =
      '$cambioUnidadBasePath/historial-pdf';
  static const String historialCambioUnidadVistaPreviaPath =
      '$historialCambioUnidadPath/vista-previa';
  static String historialCambioUnidadDescargarPath(String tipo, String clave) =>
      '$historialCambioUnidadPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/descargar';
  static String historialCambioUnidadRecuperarPath(String tipo, String clave) =>
      '$historialCambioUnidadPath/${Uri.encodeComponent(tipo)}/${Uri.encodeComponent(clave)}/recuperar';
  static const String cambioUnidadOcupantesPath =
      '$cambioUnidadBasePath/ocupantes';
  static const String cambioUnidadUnidadesPath =
      '$cambioUnidadBasePath/unidades';
  static const String cambioUnidadHistorialPath =
      '$cambioUnidadBasePath/historial';
  static const String cambioUnidadResidentesSinUnidadPath =
      '$cambioUnidadBasePath/residentes-sin-unidad';
  static const String cambioUnidadAnexarPath = '$cambioUnidadBasePath/anexar';
  static String cambioUnidadMoverPath(String vinculoId) =>
      '$cambioUnidadBasePath/vinculos/${Uri.encodeComponent(vinculoId)}/mover';
  static String cambioUnidadLiberarPath(String unidadId) =>
      '$cambioUnidadBasePath/unidades/${Uri.encodeComponent(unidadId)}/liberar';

  static const String registroProyectosPath = '/api/registro/proyectos';
  static String registroUnidadesPath(String proyectoId) =>
      '$registroProyectosPath/${Uri.encodeComponent(proyectoId)}/unidades';
  static const String registroSolicitudPath = '/api/registro/solicitud';
  static const String solicitudUnidadPath = '/api/solicitudes-unidad';
  static const String solicitudUnidadProyectosPath =
      '$solicitudUnidadPath/proyectos';
  static String solicitudUnidadUnidadesPath(String proyectoId) =>
      '$solicitudUnidadProyectosPath/${Uri.encodeComponent(proyectoId)}/unidades';
}
