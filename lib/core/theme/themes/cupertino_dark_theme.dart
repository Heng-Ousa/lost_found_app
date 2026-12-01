import 'package:flutter/cupertino.dart';

import '../constants/app_colors.dart';
import '../typography/app_text_styles.dart';

abstract final class CupertinoDarkTheme {
  CupertinoDarkTheme._();

  static CupertinoThemeData theme(String languageCode) {
    return CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.darkPrimary,
      scaffoldBackgroundColor: AppColors.darkBackground,
      barBackgroundColor: AppColors.darkSurface,
      textTheme: CupertinoTextThemeData(
        textStyle: AppTextStyles.textTheme(
          languageCode,
        ).bodyMedium!.copyWith(color: AppColors.darkOnSurface),
        navTitleTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).titleLarge!.copyWith(color: AppColors.darkOnSurface),
        navLargeTitleTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).headlineLarge!.copyWith(color: AppColors.darkOnSurface),
        actionTextStyle: AppTextStyles.textTheme(
          languageCode,
        ).labelLarge!.copyWith(color: AppColors.darkPrimary),
      ),
    );
  }
}
