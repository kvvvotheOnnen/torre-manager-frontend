import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:torre_manager_frontend/core/errors/failures.dart';
import 'package:torre_manager_frontend/core/theme/app_theme.dart';
import 'package:torre_manager_frontend/features/auth/domain/entities/usuario.dart';
import 'package:torre_manager_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:torre_manager_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:torre_manager_frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:torre_manager_frontend/features/auth/presentation/screens/login_screen.dart';

class _FakeAuthRepository implements AuthRepositoryInterface {
  @override
  Future<Either<Failure, Usuario>> login(String email, String password) async {
    return const Left(ServerFailure('Correo o contraseña incorrectas.'));
  }

  @override
  Future<Either<Failure, Usuario>> obtenerUsuarioAutenticado() async {
    return const Left(AuthenticationFailure());
  }

  @override
  Future<void> cerrarSesion() async {}
}

void main() {
  testWidgets('muestra aviso cuando las credenciales son incorrectas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeAuthRepository();
    final authBloc = AuthBloc(LoginUseCase(repository), repository);
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'noexiste@example.test');
    await tester.enterText(campos.at(1), 'incorrecta');
    await tester.tap(find.widgetWithText(FilledButton, 'Ingresar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Correo o contraseña incorrectas.'),
      findsWidgets,
    );
  });
}
