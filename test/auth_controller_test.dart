import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/app/routes/app_routes.dart';
import 'package:l_f_app/core/errors/failure.dart';
import 'package:l_f_app/core/usecases/usecase.dart';
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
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
  tearDown(() async => Get.reset());

  test(
    'clears an invalid saved session without calling remote logout',
    () async {
      final repository = _MockAuthRepository();
      final getCurrentUser = _MockGetCurrentUserUseCase();
      when(() => repository.hasToken()).thenAnswer((_) async => true);
      when(() => repository.getCachedUser()).thenAnswer((_) async => null);
      when(
        () => getCurrentUser(const NoParams()),
      ).thenAnswer((_) async => Left(const UnauthorizedFailure()));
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
    },
  );

  test(
    'keeps the cached user when restoring the session is unavailable',
    () async {
      final repository = _MockAuthRepository();
      final getCurrentUser = _MockGetCurrentUserUseCase();
      const cachedUser = UserEntity(
        id: 'user-id',
        name: 'Avery User',
        email: 'avery@example.com',
      );
      when(() => repository.hasToken()).thenAnswer((_) async => true);
      when(
        () => repository.getCachedUser(),
      ).thenAnswer((_) async => cachedUser);
      when(() => getCurrentUser(const NoParams())).thenAnswer(
        (_) async => Left(const ServerFailure('Service unavailable')),
      );

      final controller = AuthController(
        repository,
        getCurrentUser,
        _MockLogoutUseCase(),
      );

      await controller.restoreSession();

      expect(controller.user.value, cachedUser);
      verifyNever(() => repository.clearLocalSession());
    },
  );

  test(
    'refreshes the cached profile after restoring a valid session',
    () async {
      final repository = _MockAuthRepository();
      final getCurrentUser = _MockGetCurrentUserUseCase();
      const restoredUser = UserEntity(
        id: 'user-id',
        name: 'Avery User',
        email: 'avery@example.com',
      );
      when(() => repository.hasToken()).thenAnswer((_) async => true);
      when(() => repository.getCachedUser()).thenAnswer((_) async => null);
      when(
        () => getCurrentUser(const NoParams()),
      ).thenAnswer((_) async => Right(restoredUser));
      when(() => repository.cacheUser(restoredUser)).thenAnswer((_) async {});

      final controller = AuthController(
        repository,
        getCurrentUser,
        _MockLogoutUseCase(),
      );

      await controller.restoreSession();

      expect(controller.user.value, restoredUser);
      verify(() => repository.cacheUser(restoredUser)).called(1);
    },
  );

  testWidgets('logout clears the user and routes to login', (tester) async {
    final logoutUseCase = _MockLogoutUseCase();
    when(
      () => logoutUseCase(const NoParams()),
    ).thenAnswer((_) async => const Right(unit));
    const user = UserEntity(
      id: 'user-id',
      name: 'Avery User',
      email: 'avery@example.com',
    );
    final controller = AuthController(
      _MockAuthRepository(),
      _MockGetCurrentUserUseCase(),
      logoutUseCase,
    )..setUser(user);
    Get.put<AuthController>(controller);

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.home,
        getPages: [
          GetPage(
            name: AppRoutes.home,
            page: () => const Scaffold(body: Text('home')),
          ),
          GetPage(
            name: AppRoutes.login,
            page: () => const Scaffold(body: Text('login')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await controller.logout();
    await tester.pumpAndSettle();

    expect(controller.isLoggedIn, isFalse);
    expect(Get.currentRoute, AppRoutes.login);
    expect(find.text('login'), findsOneWidget);
  });
}
