import '../../../../core/errors/api_exception.dart';

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepositoryInterface {
  const AuthRepositoryImpl(this._remoteDataSource, this._tokenStorage);

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<Either<Failure, Usuario>> login(String email, String password) async {
    try {
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
      );

      await _tokenStorage.saveToken(response.accessToken);

      return Right(response.usuario.toEntity());
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        return const Left(ServerFailure('Correo o contraseña incorrectas.'));
      }

      final data = error.data;
      if (data is Map) {
        final mensaje = data['message'];
        if (mensaje is String && mensaje.isNotEmpty) {
          return Left(ServerFailure(mensaje));
        }
      }

      return const Left(ServerFailure());
    } on FormatException {
      return const Left(ServerFailure());
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<Either<Failure, Usuario>> obtenerUsuarioAutenticado() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return const Left(AuthenticationFailure());
    }

    try {
      final dto = await _remoteDataSource.me();
      return Right(dto.toEntity());
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _tokenStorage.clear();
        return const Left(AuthenticationFailure());
      }
      return const Left(ServerFailure());
    } catch (_) {
      return const Left(UnexpectedFailure());
    }
  }

  @override
  Future<void> cerrarSesion() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // Best effort: aunque el token ya no sea válido, se limpia localmente.
    }
    await _tokenStorage.clear();
  }
}
