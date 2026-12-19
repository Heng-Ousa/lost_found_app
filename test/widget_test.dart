import 'dart:io';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart' as dio;
import 'package:l_f_app/core/network/api_client.dart';
import 'package:l_f_app/core/network/dio_client.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/app/routes/app_pages.dart';
import 'package:l_f_app/app/routes/app_routes.dart';
import 'package:l_f_app/core/constants/storage_keys.dart';
import 'package:l_f_app/core/localization/language_controller.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/core/theme/theme_controller.dart';
import 'package:l_f_app/core/usecases/usecase.dart';
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
import 'package:l_f_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:l_f_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:l_f_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:l_f_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:l_f_app/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockLocalStorageService extends Mock implements LocalStorageService {}

class _MockGetCurrentUserUseCase extends Mock
    implements GetCurrentUserUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

class _Client extends Mock implements DioClient {}

void main() {
  setUp(() {
    final client = _Client();
    final driver = dio.Dio();
    driver.interceptors.add(
      dio.InterceptorsWrapper(
        onRequest: (options, handler) {
          final phones = options.queryParameters['categoryId'] == 'phone';
          final data = switch (options.path) {
            '/api/categories' => [
              {'id': 'phone', 'name': 'Phones'},
            ],
            '/api/notifications/unread-count' => 0,
            '/api/users/me' => {'name': 'Avery User'},
            '/api/items/cursor' => {
              'content': [
                for (final name in [if (!phones) 'Wallet', 'Phone'])
                  {
                    'id': name,
                    'name': name,
                    'type': 'LOST',
                    'createdAt': '2026-01-01T00:00:00Z',
                    'status': 'OPEN',
                  },
              ],
              'hasNext': false,
            },
            '/api/saved-items/cursor' ||
            '/api/items/my/cursor' ||
            '/api/conversations/cursor' => {'content': [], 'hasNext': false},
            _ => throw StateError(options.path),
          };
          handler.resolve(
            dio.Response(
              requestOptions: options,
              statusCode: 200,
              data: {'data': data},
            ),
          );
        },
      ),
    );
    when(() => client.dio).thenReturn(driver);
    Get.put<DioClient>(client);
    Get.put(ApiClient(client));
  });
  tearDown(Get.reset);

  testWidgets('first launch routes splash to onboarding', (tester) async {
    const asset = 'assets/data/onboarding.json';
    final bytes = File(asset).readAsBytesSync();
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (message) async =>
          String.fromCharCodes(message!.buffer.asUint8List()) == asset
          ? ByteData.sublistView(bytes)
          : null,
    );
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
    expect(find.byType(OnboardingIllustration), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNWidgets(4));

    for (var page = 0; page < 3; page++) {
      await tester.fling(find.byType(PageView), const Offset(-600, 0), 1000);
      await tester.pumpAndSettle();
    }

    expect(find.byType(OnboardingIllustration), findsOneWidget);
    expect(find.text('onboarding_allow_location'), findsOneWidget);
    expect(find.text('onboarding_not_now'), findsOneWidget);
  });

  testWidgets('splash restores a saved session directly to home', (
    tester,
  ) async {
    final localStorage = _MockLocalStorageService();
    when(
      () => localStorage.read<bool>(StorageKeys.onboardingDone),
    ).thenReturn(true);
    when(
      () => localStorage.read<String>(StorageKeys.themeMode),
    ).thenReturn(null);
    when(() => localStorage.read<String>(StorageKeys.locale)).thenReturn(null);
    when(() => localStorage.write(any(), any())).thenAnswer((_) async {});
    Get.put<LocalStorageService>(localStorage);
    Get.put<ThemeController>(ThemeController(localStorage));
    Get.put<LanguageController>(LanguageController(localStorage));

    const user = UserEntity(
      id: 'user-id',
      name: 'Avery User',
      email: 'avery@example.com',
    );
    final repository = _MockAuthRepository();
    final getCurrentUser = _MockGetCurrentUserUseCase();
    when(() => repository.hasToken()).thenAnswer((_) async => true);
    when(() => repository.getCachedUser()).thenAnswer((_) async => null);
    when(() => repository.cacheUser(user)).thenAnswer((_) async {});
    when(
      () => getCurrentUser(const NoParams()),
    ).thenAnswer((_) async => const Right(user));
    Get.put<AuthController>(
      AuthController(repository, getCurrentUser, _MockLogoutUseCase()),
    );

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: AppRoutes.splash, getPages: AppPages.pages),
    );
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.home);
    expect(find.text('home'), findsOneWidget);
    expect(Get.find<AuthController>().user.value, user);
  });

  testWidgets('registered home route displays the authenticated user', (
    tester,
  ) async {
    final localStorage = _MockLocalStorageService();
    when(
      () => localStorage.read<String>(StorageKeys.themeMode),
    ).thenReturn(null);
    when(() => localStorage.read<String>(StorageKeys.locale)).thenReturn(null);
    when(() => localStorage.write(any(), any())).thenAnswer((_) async {});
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

    expect(find.text('home'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('search'), findsOneWidget);
    expect(find.text('chat'), findsOneWidget);
    expect(find.text('profile'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    await tester.tap(find.text('Phones'));
    await tester.pumpAndSettle();
    expect(find.text('Phone'), findsOneWidget);
    expect(find.text('Wallet'), findsNothing);
    await tester.tap(find.text('home_category_all'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsOneWidget);
    await tester.tap(find.text('home_view_map'));
    await tester.pumpAndSettle();
    expect(find.text('Map is not implemented yet.'), findsOneWidget);
    await tester.tap(find.text('ok'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('search').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('chat').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(
      find.text('Start a conversation from an item report.'),
      findsOneWidget,
    );

    await tester.tap(find.text('profile').last);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, AppRoutes.home);
    expect(find.text('My reports'), findsOneWidget);
    expect(find.text('Avery User'), findsOneWidget);
    expect(find.text('avery@example.com'), findsOneWidget);
    expect(find.text('logout'), findsOneWidget);

    await tester.tap(find.text('settings'));
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);
    expect(find.text('preferences'), findsOneWidget);
    expect(find.text('theme'), findsOneWidget);
    expect(find.text('language'), findsOneWidget);
    expect(find.text('system'), findsOneWidget);
    expect(find.text('light'), findsOneWidget);
    expect(find.text('dark'), findsOneWidget);

    await tester.tap(find.text('light'));
    await tester.pumpAndSettle();
    expect(Get.find<ThemeController>().themeMode.value, ThemeMode.light);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('My reports'), findsOneWidget);
  });
}
