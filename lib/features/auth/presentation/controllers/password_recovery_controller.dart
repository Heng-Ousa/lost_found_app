import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/repositories/auth_repository.dart';

class PasswordRecoveryController extends GetxController {
  PasswordRecoveryController(this._repository);

  final AuthRepository _repository;
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final submitting = false.obs;
  final sent = false.obs;
  final error = ''.obs;

  Future<void> submit() async {
    if (submitting.value || !(formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    error.value = '';
    submitting.value = true;
    try {
      final result = await _repository.requestPasswordReset(email.text.trim());
      if (isClosed) return;
      result.fold(
        (failure) => error.value = failure.message,
        (_) => sent.value = true,
      );
    } finally {
      if (!isClosed) submitting.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }
}
