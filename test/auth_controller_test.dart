import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l_f_app/core/errors/failure.dart';
import 'package:l_f_app/core/usecases/usecase.dart';
import 'package:l_f_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:l_f_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:l_f_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockGetCurrentUserUseCase extends Mock
    implements GetCurrentUserUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

void main() {
  test('clears an invalid saved session without calling remote logout',
      () async {
    final repository = _MockAuthRepository();
    final getCurrentUser = _MockGetCurrentUserUseCase();
    when(() => repository.hasToken()).thenAnswer((_) async => true);
    when(() => getCurrentUser(const NoParams()))
        .thenAnswer((_) async => Left(const UnauthorizedFailure()));
    when(() => repository.clearLocalSession()).thenAnswer((_) async {});

    final controller = AuthController(
      repository,
      getCurrentUser,
      _MockLogoutUseCase(),
    );

    await controller.restoreSession();

    expect(controller.isLoggedIn, isFalse);
    verify(() => repository.clearLocalSession()).called(1);
    verifyNever(() => repository.logout());
  });
}
