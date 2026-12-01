
import 'package:flutter/cupertino.dart';

import '../constants/app_colors.dart';
import '../typography/app_text_styles.dart';

abstract final class CupertinoLightTheme {
  CupertinoLightTheme._();

  static CupertinoThemeData theme(String languageCode) {
    return CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      barBackgroundColor: AppColors.surface,
      textTheme: CupertinoTextThemeData(
        textStyle: AppTextStyles.textTheme(languageCode).bodyMedium!,
        navTitleTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).titleLarge!,
        navLargeTitleTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).headlineLarge!,
        actionTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).labelLarge!,
      ),
    );
  }
}
