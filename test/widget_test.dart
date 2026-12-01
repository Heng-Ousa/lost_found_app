import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/app/routes/app_pages.dart';
import 'package:l_f_app/app/routes/app_routes.dart';
import 'package:l_f_app/core/constants/storage_keys.dart';
import 'package:l_f_app/core/localization/language_controller.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/core/theme/theme_controller.dart';
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
import 'package:l_f_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:l_f_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:l_f_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:l_f_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockLocalStorageService extends Mock implements LocalStorageService {}

class _MockGetCurrentUserUseCase extends Mock
    implements GetCurrentUserUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

void main() {
  tearDown(Get.reset);

  testWidgets('first launch routes splash to onboarding', (tester) async {
    final localStorage = _MockLocalStorageService();
    when(
      () => localStorage.read<bool>(StorageKeys.onboardingDone),
    ).thenReturn(false);
    Get.put<LocalStorageService>(localStorage);
    Get.put<AuthController>(
      AuthController(
        _MockAuthRepository(),
        _MockGetCurrentUserUseCase(),
        _MockLogoutUseCase(),
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppRoutes.splash, getPages: AppPages.pages),
    );
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.onboarding);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('registered home route displays the authenticated user', (
    tester,
  ) async {
    final localStorage = _MockLocalStorageService();
    when(
      () => localStorage.read<String>(StorageKeys.themeMode),
    ).thenReturn(null);
    when(() => localStorage.read<String>(StorageKeys.locale)).thenReturn(null);
    Get.put<LocalStorageService>(localStorage);
    Get.put<ThemeController>(ThemeController(localStorage));
    Get.put<LanguageController>(LanguageController(localStorage));

    final authController =
        AuthController(
          _MockAuthRepository(),
          _MockGetCurrentUserUseCase(),
          _MockLogoutUseCase(),
        )..setUser(
          const UserEntity(
            id: 'user-id',
            name: 'Avery User',
            email: 'avery@example.com',
          ),
        );
    Get.put<AuthController>(authController);

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppRoutes.home, getPages: AppPages.pages),
    );
    await tester.pumpAndSettle();

    expect(find.text('Avery User'), findsOneWidget);
    expect(find.text('avery@example.com'), findsOneWidget);
    expect(find.text('home'), findsNWidgets(2));
    expect(find.text('search'), findsOneWidget);
    expect(find.text('chat'), findsOneWidget);
    expect(find.text('profile'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('search').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('chat').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(find.text('chat_empty_title'), findsOneWidget);

    await tester.tap(find.text('profile').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(find.text('profile_account_title'), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });
}
