import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/tenant/proyecto_activo_store.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/proyecto_detalle.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/tipo_condominio.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/entities/unidad_del_proyecto.dart';
import 'package:torre_manager_frontend/features/superadmin/domain/repositories/superadmin_repository.dart';
import 'package:torre_manager_frontend/features/tenant/domain/usecases/listar_mis_proyectos_usecase.dart';
import 'package:torre_manager_frontend/features/tenant/presentation/bloc/tenant_bloc.dart';

const _alfa = ProyectoDetalle(
  id: '1',
  nombre: 'Alfa',
  descripcion: null,
  tipoCondominio: TipoCondominio.torres,
  modulos: [],
  instalacionesExtra: [],
  adminIds: [],
  rol: 'administrador',
);

const _beta = ProyectoDetalle(
  id: '2',
  nombre: 'Beta',
  descripcion: null,
  tipoCondominio: TipoCondominio.torres,
  modulos: [],
  instalacionesExtra: [],
  adminIds: [],
  rol: 'propietario',
  unidades: [
    UnidadDelProyecto(unidadPrincipalId: '9', unidad: '501', agrupacion: 'B'),
  ],
);

class _FakeSuperadminRepository implements SuperadminRepositoryInterface {
  @override
  Future<Either<Failure, List<ProyectoDetalle>>> listarMisProyectos() async =>
      const Right([_alfa, _beta]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MemoriaProyectoActivoStore implements ProyectoActivoStore {
  _MemoriaProyectoActivoStore([this.valor]);

  String? valor;

  @override
  Future<void> clear() async => valor = null;

  @override
  Future<String?> readProyectoId() async => valor;

  @override
  Future<void> saveProyectoId(String proyectoId) async => valor = proyectoId;
}

void main() {
  late _MemoriaProyectoActivoStore store;
  late TenantBloc bloc;

  setUp(() {
    store = _MemoriaProyectoActivoStore('1');
    bloc = TenantBloc(
      listarMisProyectosUseCase: ListarMisProyectosUseCase(
        _FakeSuperadminRepository(),
      ),
      proyectoActivoStore: store,
    );
  });

  tearDown(() => bloc.close());

  test(
    'alternar de proyecto conserva la lista y cambia el rol activo',
    () async {
      bloc.add(const TenantResuelto());
      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<TenantState>().having(
            (s) => s.status,
            'status',
            TenantStatus.listo,
          ),
        ),
      );
      expect(bloc.state.rolActivo, Rol.administrador);

      bloc.add(const TenantProyectoSeleccionado('2'));
      await expectLater(
        bloc.stream,
        emits(
          isA<TenantState>().having((s) => s.proyectoActivoId, 'activo', '2'),
        ),
      );

      expect(bloc.state.proyectos, [_alfa, _beta]);
      expect(bloc.state.rolActivo, Rol.propietario);
      expect(bloc.state.proyectoActivo?.unidades.single.etiqueta, '501 · B');
      expect(store.valor, '2');
    },
  );

  test('ignora un proyecto que no está en la lista', () async {
    bloc.add(const TenantResuelto());
    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<TenantState>().having(
          (s) => s.status,
          'status',
          TenantStatus.listo,
        ),
      ),
    );

    bloc.add(const TenantProyectoSeleccionado('99'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.proyectoActivoId, '1');
    expect(store.valor, '1');
  });
}
