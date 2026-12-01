import 'dart:convert';

import 'package:flutter/services.dart';

class TranslationService {
  static final Map<String, Map<String, String>> keys = {};

  static Future<void> load() async {
    for (final code in ['en_US', 'km_KH']) {
      final raw = await rootBundle.loadString('assets/translations/$code.json');
      keys[code] = (json.decode(raw) as Map).cast<String, String>();
    }
  }
}
