
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'light_theme.dart';
import 'dark_theme.dart';
import 'cupertino_light_theme.dart';
import 'cupertino_dark_theme.dart';

abstract final class AppTheme {
  AppTheme._();
  // MATERIAL THEMES
  static ThemeData light(String languageCode) {
    return LightTheme.theme(languageCode);
  }

  static ThemeData dark(String languageCode) {
    return DarkTheme.theme(languageCode);
  }
  // CUPERTINO THEMES
  static CupertinoThemeData cupertinoLight(String languageCode) {
    return CupertinoLightTheme.theme(languageCode);
  }

  static CupertinoThemeData cupertinoDark(String languageCode) {
    return CupertinoDarkTheme.theme(languageCode);
  }
}
