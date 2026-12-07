import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/errors/failure.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:l_f_app/features/auth/presentation/controllers/password_recovery_controller.dart';
import 'package:l_f_app/features/auth/presentation/screens/password_recovery_screen.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements AuthRepository {}

void main() {
  tearDown(Get.reset);
  testWidgets(
    'recovery keeps the form on errors and confirms an accepted retry',
    (tester) async {
      final repo = _Repo();
      const email = 'hello@example.com';
      when(() => repo.requestPasswordReset(email)).thenAnswer(
        (_) async => const Left(ServerFailure('Recovery unavailable')),
      );
      Get.put(PasswordRecoveryController(repo));
      await tester.pumpWidget(
        const GetMaterialApp(home: PasswordRecoveryScreen()),
      );
      final send = find.text(LocaleKeys.sendResetLink);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text(LocaleKeys.emailRequired), findsOneWidget);
      verifyNever(() => repo.requestPasswordReset(any()));

      await tester.enterText(find.byType(TextFormField), email);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text('Recovery unavailable'), findsOneWidget);

      when(
        () => repo.requestPasswordReset(email),
      ).thenAnswer((_) async => const Right(unit));
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(find.text(LocaleKeys.checkEmail), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    },
  );
}
