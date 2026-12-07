import 'dart:convert';

import 'package:get/get.dart';

import '../localization/locale_keys.dart';

class FormValidator {
  FormValidator._();

  static String? required(String? v, [String field = '']) =>
      (v == null || v.trim().isEmpty)
      ? '$field ${LocaleKeys.fieldRequired.tr}'
      : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return LocaleKeys.emailRequired.tr;
    final ok = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(v.trim());
    return ok ? null : LocaleKeys.invalidEmail.tr;
  }

  static String? password(String? v) {
    if (v == null || v.trim().isEmpty) return LocaleKeys.passwordRequired.tr;
    if (v.runes.length < 8 || utf8.encode(v).length > 72) {
      return LocaleKeys.minimumPasswordLength.tr;
    }
    return null;
  }

  static String? loginPassword(String? v) =>
      (v == null || v.isEmpty) ? LocaleKeys.passwordRequired.tr : null;

  static String? optionalPhone(String? v) {
    final phone = v?.trim() ?? '';
    if (phone.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9\s().-]+$').hasMatch(phone)) {
      return LocaleKeys.invalidPhone.tr;
    }

    final digitCount = phone.replaceAll(RegExp(r'\D'), '').length;
    return digitCount >= 7 && digitCount <= 15
        ? null
        : LocaleKeys.invalidPhone.tr;
  }
}
