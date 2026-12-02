import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/app/routes/app_routes.dart';
import 'package:l_f_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:l_f_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:l_f_app/features/auth/presentation/controllers/login_controller.dart';
import 'package:l_f_app/features/auth/presentation/controllers/signup_controller.dart';
import 'package:l_f_app/features/auth/presentation/screens/login_screen.dart';
import 'package:l_f_app/features/auth/presentation/screens/signup_screen.dart';
import 'package:l_f_app/features/auth/presentation/widgets/login_form.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoginUseCase extends Mock implements LoginUseCase {}

class _MockSignupUseCase extends Mock implements SignupUseCase {}

void main() {
  setUpAll(() => registerFallbackValue(const SignupParams('', '', '')));
  tearDown(Get.reset);

  testWidgets('signup requires terms acceptance before submission', (
    tester,
  ) async {
    final signupUseCase = _MockSignupUseCase();
    Get.put<SignupController>(SignupController(signupUseCase));

    await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.byType(Checkbox), findsOneWidget);

    final submitButton = find.text('create_account_button');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('terms_acceptance_required'), findsOneWidget);
    verifyNever(() => signupUseCase(any()));
  });

  testWidgets(
    'returning from signup restores login without reusing its form key',
    (tester) async {
      Get.put<LoginController>(LoginController(_MockLoginUseCase()));
      Get.put<SignupController>(SignupController(_MockSignupUseCase()));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AppRoutes.login,
          getPages: [
            GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
            GetPage(name: AppRoutes.signup, page: () => const SignupScreen()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('register'));
      await tester.pumpAndSettle();
      expect(Get.currentRoute, AppRoutes.signup);

      await tester.tap(find.text('login'));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.login);
      expect(find.byType(LoginForm), findsOneWidget);
      expect(find.byType(SignupScreen), findsNothing);
    },
  );
}
