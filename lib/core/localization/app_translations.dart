import 'package:get/get.dart';

import 'translation_service.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => TranslationService.keys;
}
