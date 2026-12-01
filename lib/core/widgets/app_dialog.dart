import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../localization/locale_keys.dart';
import 'app_button.dart';

class AppDialog {
  AppDialog._();

  static void showError(String message, {String? title}) {
    final resolvedTitle = title ?? LocaleKeys.error.tr;
    if (isCupertinoPlatform) {
      Get.dialog(
        Builder(
          builder: (context) {
            final theme = Theme.of(context);
            return CupertinoTheme(
              data: CupertinoThemeData(
                brightness: theme.brightness,
                primaryColor: theme.colorScheme.primary,
              ),
              child: CupertinoAlertDialog(
                title: Text(resolvedTitle),
                content: Text(message),
                actions: [
                  CupertinoDialogAction(
                    onPressed: Get.back,
                    child: Text(LocaleKeys.ok.tr),
                  ),
                ],
              ),
            );
          },
        ),
      );
    } else {
      Get.dialog(
        AlertDialog(
          title: Text(resolvedTitle),
          content: Text(message),
          actions: [
            TextButton(onPressed: Get.back, child: Text(LocaleKeys.ok.tr)),
          ],
        ),
      );
    }
  }
}
