import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/features/main_navigation/settings/account_security_screen.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('password preview requires matching valid passwords', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: AccountSecurityScreen(action: SecurityAction.changePassword),
      ),
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'sample-old');
    await tester.enterText(fields.at(1), 'sample-new');
    await tester.enterText(fields.at(2), 'mistyped');
    final save = find.text(LocaleKeys.savePassword);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.passwordMismatch), findsOneWidget);
    await tester.enterText(fields.at(2), 'sample-new');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.passwordPreviewDone), findsOneWidget);
    expect(fields, findsNothing);
  });

  testWidgets(
    'deletion requires a password, acknowledgement and final confirmation',
    (tester) async {
      await tester.pumpWidget(
        const GetMaterialApp(
          home: AccountSecurityScreen(action: SecurityAction.deleteAccount),
        ),
      );
      final submit = find.widgetWithText(
        FilledButton,
        LocaleKeys.deleteAccount,
      );
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text(LocaleKeys.passwordRequired), findsOneWidget);
      expect(find.text(LocaleKeys.consentRequired), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'sample');
      await tester.tap(find.byType(Checkbox));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      await tester.tap(find.text(LocaleKeys.keepAccount));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: submit),
      );
      await tester.pumpAndSettle();
      expect(find.text(LocaleKeys.deletionPreviewDone), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    },
  );
}
