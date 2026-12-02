import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/entities/adjunto_comunicado.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/entities/comunicado.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/entities/tipo_comunicado.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/repositories/comunicados_repository.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/crear_comunicado_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/eliminar_comunicado_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/listar_alertas_comunicados_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/listar_historial_comunicados_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/listar_noticias_comunicados_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/domain/usecases/resolver_comunicado_usecase.dart';
import 'package:torre_manager_frontend/features/alertas_noticias/presentation/bloc/comunicados_bloc.dart';

Comunicado _comunicado({
  String id = 'comunicado-1',
  TipoComunicado tipo = TipoComunicado.noticia,
  String titulo = 'Aviso de la comunidad',
  String mensaje = 'Contenido del aviso.',
  CategoriaComunicado categoria = CategoriaComunicado.comunidad,
  DestinatariosComunicado destinatarios =
      DestinatariosComunicado.todaLaComunidad,
  EstadoComunicado? estado,
  bool puedeResolver = false,
  bool puedeEliminar = false,
  MetricasLectura? metricas,
  DateTime? creadoEn,
}) {
  final estadoFinal = estado ??
      (tipo == TipoComunicado.alerta
          ? EstadoComunicado.activa
          : EstadoComunicado.publicada);
  return Comunicado(
    id: id,
    proyectoId: 'proyecto-1',
    tipo: tipo,
    tipoEtiqueta: tipo.etiqueta,
    titulo: titulo,
    mensaje: mensaje,
    categoria: categoria,
    categoriaEtiqueta: categoria.etiqueta,
    destinatarios: destinatarios,
    destinatariosEtiqueta: destinatarios.etiqueta,
    estado: estadoFinal,
    estadoEtiqueta: estadoFinal.etiqueta,
    archivoUrl: null,
    archivoNombre: null,
    archivoMime: null,
    requiereConfirmacion: tipo == TipoComunicado.noticia,
    autorId: 'admin-1',
    autorNombre: 'Administración',
    creadoEn: creadoEn ?? DateTime(2026, 12, 1, 10, 30),
    resueltoEn: null,
    puedeResolver: puedeResolver,
    puedeEliminar: puedeEliminar,
    metricas: metricas,
  );
}

class _FakeComunicadosRepository implements ComunicadosRepositoryInterface {
  _FakeComunicadosRepository({
    List<Comunicado>? alertas,
    List<Comunicado>? noticias,
    List<Comunicado>? historial,
  }) : alertasLista = alertas ?? [],
       noticiasLista = noticias ?? [],
       historialLista = historial ?? [];

  List<Comunicado> alertasLista;
  List<Comunicado> noticiasLista;
  List<Comunicado> historialLista;
  bool falla = false;

  int alertasLlamadas = 0;
  int noticiasLlamadas = 0;
  int historialLlamadas = 0;
  int crearLlamadas = 0;
  int resolverLlamadas = 0;
  int eliminarLlamadas = 0;
  String? ultimoIdResuelto;
  String? ultimoIdEliminado;

  @override
  Future<Either<Failure, List<Comunicado>>> listarAlertas() async {
    alertasLlamadas++;
    if (falla) return const Left(ServerFailure('Sin conexión.'));
    return Right(alertasLista);
  }

  @override
  Future<Either<Failure, List<Comunicado>>> listarNoticias({
    CategoriaComunicado? categoria,
  }) async {
    noticiasLlamadas++;
    if (falla) return const Left(ServerFailure('Sin conexión.'));
    final filtradas = categoria == null
        ? noticiasLista
        : noticiasLista.where((item) => item.categoria == categoria).toList();
    return Right(filtradas);
  }

  @override
  Future<Either<Failure, List<Comunicado>>> listarHistorial() async {
    historialLlamadas++;
    if (falla) return const Left(ServerFailure('Sin conexión.'));
    return Right(historialLista);
  }

  @override
  Future<Either<Failure, Comunicado>> crear({
    required TipoComunicado tipo,
    required String titulo,
    required String mensaje,
    required CategoriaComunicado categoria,
    required DestinatariosComunicado destinatarios,
    AdjuntoComunicado? adjunto,
  }) async {
    crearLlamadas++;
    if (falla) return const Left(ServerFailure('No se pudo publicar.'));
    final nuevo = _comunicado(
      id: 'creado-1',
      tipo: tipo,
      titulo: titulo,
      mensaje: mensaje,
      categoria: categoria,
      destinatarios: destinatarios,
      puedeResolver: tipo == TipoComunicado.alerta,
      puedeEliminar: tipo == TipoComunicado.noticia,
    );
    return Right(nuevo);
  }

  @override
  Future<Either<Failure, Comunicado>> resolver(String id) async {
    resolverLlamadas++;
    ultimoIdResuelto = id;
    if (falla) return const Left(ServerFailure('No se pudo resolver.'));
    return Right(
      _comunicado(
        id: id,
        tipo: TipoComunicado.alerta,
        estado: EstadoComunicado.resuelta,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> eliminar(String id) async {
    eliminarLlamadas++;
    ultimoIdEliminado = id;
    if (falla) return const Left(ServerFailure('No se pudo eliminar.'));
    return const Right(null);
  }
}

Future<void> _esperar() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _FakeComunicadosRepository repository;
  late ComunicadosBloc bloc;

  setUp(() {
    repository = _FakeComunicadosRepository();
    bloc = ComunicadosBloc(
      listarAlertas: ListarAlertasComunicadosUseCase(repository),
      listarNoticias: ListarNoticiasComunicadosUseCase(repository),
      listarHistorial: ListarHistorialComunicadosUseCase(repository),
      crear: CrearComunicadoUseCase(repository),
      resolver: ResolverComunicadoUseCase(repository),
      eliminar: EliminarComunicadoUseCase(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('un residente carga alertas y noticias sin consultar el historial', () async {
    repository.alertasLista = [
      _comunicado(
        id: 'alerta-1',
        tipo: TipoComunicado.alerta,
        titulo: 'Corte de agua',
        puedeResolver: true,
      ),
    ];
    repository.noticiasLista = [
      _comunicado(id: 'noticia-1', titulo: 'Asamblea'),
    ];
    repository.historialLista = [
      _comunicado(id: 'historial-1', tipo: TipoComunicado.alerta),
    ];

    bloc.add(const ComunicadosSolicitados(esGestor: false));
    await _esperar();

    expect(bloc.state.status, ComunicadosStatus.cargado);
    expect(bloc.state.esGestor, isFalse);
    expect(bloc.state.vista, VistaComunicados.tablero);
    expect(bloc.state.alertas, hasLength(1));
    expect(bloc.state.noticias, hasLength(1));
    expect(bloc.state.historial, isEmpty);
    expect(repository.historialLlamadas, 0);
    expect(bloc.state.tieneError, isFalse);
  });

  test('un gestor carga el historial y conserva su vista', () async {
    repository.alertasLista = [
      _comunicado(id: 'alerta-1', tipo: TipoComunicado.alerta, puedeResolver: true),
    ];
    repository.noticiasLista = [
      _comunicado(id: 'noticia-1', puedeEliminar: true),
    ];
    repository.historialLista = [
      _comunicado(id: 'alerta-1', tipo: TipoComunicado.alerta, puedeResolver: true, puedeEliminar: false),
      _comunicado(id: 'noticia-1', puedeEliminar: true),
    ];

    bloc.add(const ComunicadosSolicitados(esGestor: true));
    await _esperar();

    expect(bloc.state.status, ComunicadosStatus.cargado);
    expect(bloc.state.esGestor, isTrue);
    expect(bloc.state.historial, hasLength(2));
    expect(bloc.state.historialPendiente, hasLength(1));
    expect(repository.historialLlamadas, 1);
  });

  test('crear una noticia la inserta al inicio y muestra el mensaje', () async {
    bloc.add(const ComunicadosSolicitados(esGestor: false));
    await _esperar();

    bloc.add(
      const ComunicadoCreadoSolicitado(
        tipo: TipoComunicado.noticia,
        titulo: 'Nueva noticia',
        mensaje: 'Detalle de la noticia.',
        categoria: CategoriaComunicado.mantenimiento,
        destinatarios: DestinatariosComunicado.todaLaComunidad,
      ),
    );
    await _esperar();

    expect(repository.crearLlamadas, 1);
    expect(bloc.state.noticias.first.id, 'creado-1');
    expect(bloc.state.noticias.first.titulo, 'Nueva noticia');
    expect(bloc.state.mensaje, 'Noticia publicada y notificada.');
    expect(bloc.state.vista, VistaComunicados.tablero);
    expect(bloc.state.creando, isFalse);
  });

  test('resolver una alerta la quita del tablero y actualiza el historial', () async {
    final alerta = _comunicado(
      id: 'alerta-1',
      tipo: TipoComunicado.alerta,
      puedeResolver: true,
    );
    repository.alertasLista = [alerta];
    repository.historialLista = [alerta];

    bloc.add(const ComunicadosSolicitados(esGestor: true));
    await _esperar();

    bloc.add(const ComunicadoResolverSolicitado('alerta-1'));
    await _esperar();

    expect(repository.ultimoIdResuelto, 'alerta-1');
    expect(bloc.state.alertas, isEmpty);
    expect(bloc.state.historial.single.estado, EstadoComunicado.resuelta);
    expect(bloc.state.mensaje, 'Alerta marcada como resuelta.');
    expect(bloc.state.procesandoId, isNull);
  });

  test('eliminar una noticia la quita del tablero y del historial', () async {
    final noticia = _comunicado(id: 'noticia-1', puedeEliminar: true);
    repository.noticiasLista = [noticia];
    repository.historialLista = [noticia];

    bloc.add(const ComunicadosSolicitados(esGestor: true));
    await _esperar();

    bloc.add(const ComunicadoEliminarSolicitado('noticia-1'));
    await _esperar();

    expect(repository.ultimoIdEliminado, 'noticia-1');
    expect(bloc.state.noticias, isEmpty);
    expect(bloc.state.historial, isEmpty);
    expect(bloc.state.mensaje, 'Comunicado eliminado.');
  });

  test('ocultar una alerta la excluye de las alertas visibles', () async {
    repository.alertasLista = [
      _comunicado(id: 'alerta-1', tipo: TipoComunicado.alerta),
    ];

    bloc.add(const ComunicadosSolicitados(esGestor: false));
    await _esperar();

    expect(bloc.state.alertasVisibles, hasLength(1));
    bloc.add(const AlertaComunicadoOcultada('alerta-1'));
    await _esperar();

    expect(bloc.state.alertas, hasLength(1));
    expect(bloc.state.alertasVisibles, isEmpty);
  });

  test('filtra las noticias por categoría sin recargar', () async {
    repository.noticiasLista = [
      _comunicado(
        id: 'noticia-comunidad',
        categoria: CategoriaComunicado.comunidad,
      ),
      _comunicado(
        id: 'noticia-mantenimiento',
        categoria: CategoriaComunicado.mantenimiento,
      ),
    ];

    bloc.add(const ComunicadosSolicitados(esGestor: false));
    await _esperar();
    bloc.add(
      const CategoriaComunicadosCambiada(CategoriaComunicado.mantenimiento),
    );
    await _esperar();

    expect(bloc.state.noticiasFiltradas, hasLength(1));
    expect(bloc.state.noticiasFiltradas.single.id, 'noticia-mantenimiento');
    expect(repository.noticiasLlamadas, 1);
  });

  test('un error de carga deja el estado en error con el mensaje', () async {
    repository.falla = true;

    bloc.add(const ComunicadosSolicitados(esGestor: false));
    await _esperar();

    expect(bloc.state.status, ComunicadosStatus.error);
    expect(bloc.state.mensaje, 'Sin conexión.');
  });

  test('refrescar vuelve a consultar y conserva el rol de gestor', () async {
    repository.alertasLista = [
      _comunicado(id: 'alerta-1', tipo: TipoComunicado.alerta),
    ];
    repository.historialLista = [
      _comunicado(id: 'alerta-1', tipo: TipoComunicado.alerta),
    ];

    bloc.add(const ComunicadosSolicitados(esGestor: true));
    await _esperar();
    expect(repository.alertasLlamadas, 1);
    expect(repository.historialLlamadas, 1);

    bloc.add(const ComunicadosRefrescadas());
    await _esperar();

    expect(repository.alertasLlamadas, 2);
    expect(repository.historialLlamadas, 2);
    expect(bloc.state.esGestor, isTrue);
    expect(bloc.state.status, ComunicadosStatus.cargado);
  });
}
