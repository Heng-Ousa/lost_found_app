import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import '../core/localization/app_translations.dart';
import '../core/localization/language_controller.dart';
import '../core/localization/locale_config.dart';
import '../core/theme/themes/app_theme.dart';
import '../core/theme/theme_controller.dart';
import 'app_binding.dart';
import 'config/app_config.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final themeController = Get.find<ThemeController>();
      final languageController = Get.find<LanguageController>();
      final locale = languageController.locale.value;
      final languageCode = locale.languageCode;

      return GetMaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(languageCode),
        darkTheme: AppTheme.dark(languageCode),
        themeMode: themeController.themeMode.value,
        initialBinding: AppBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        translations: AppTranslations(),
        locale: locale,
        fallbackLocale: LocaleConfig.fallbackLocale,
        supportedLocales: LocaleConfig.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
      );
    });
  }
}
