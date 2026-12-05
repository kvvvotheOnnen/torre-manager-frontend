import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/empleado.dart';
import '../entities/empleado_historial.dart';

abstract interface class EmpleadosRepository {
  Future<Either<Failure, List<Empleado>>> listar();

  Future<Either<Failure, Empleado>> crear({
    required String nombreCompleto,
    required String ocupacion,
    required String rut,
    required String telefono,
    required String telefonoEmergencia,
  });

  Future<Either<Failure, Empleado>> actualizarSueldo({
    required String id,
    required int sueldoBruto,
  });

  Future<Either<Failure, void>> eliminar(String id);

  Future<Either<Failure, List<EmpleadoHistorial>>> listarHistorial();
}
