import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../constants/storage_keys.dart';
import '../storage/local_storage_service.dart';
import 'locale_config.dart';

class LanguageController extends GetxController {
  LanguageController(this._storage) : locale = _readLocale(_storage).obs;

  final LocalStorageService _storage;
  final Rx<Locale> locale;

  static Locale _readLocale(LocalStorageService storage) {
    final savedLocale = storage.read<String>(StorageKeys.locale);
    for (final supportedLocale in LocaleConfig.supportedLocales) {
      if (supportedLocale.toString() == savedLocale) {
        return supportedLocale;
      }
    }
    return LocaleConfig.defaultLocale;
  }

  Future<void> setLocale(Locale value) async {
    if (!LocaleConfig.supportedLocales.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported locale');
    }

    locale.value = value;
    await Get.updateLocale(value);
    await _storage.write(StorageKeys.locale, value.toString());
  }
}
