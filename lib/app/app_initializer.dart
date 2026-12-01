import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_storage/get_storage.dart';

import '../core/localization/translation_service.dart';

class AppInitializer {
  AppInitializer._();

  static Future<void> init(String env) async {
    await dotenv.load(fileName: '.env.$env');
    await GetStorage.init();
    await TranslationService.load();
  }
}
