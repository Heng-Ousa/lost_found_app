import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/usecases/signup_usecase.dart';
import 'auth_controller.dart';

class SignupController extends GetxController {
  final SignupUseCase _signup;
  SignupController(this._signup);

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final isLoading = false.obs;

  Future<void> submit(GlobalKey<FormState> formKey) async {
    if (isLoading.value || !(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final phone = phoneCtrl.text.trim();
    final result = await _signup(
      SignupParams(
        nameCtrl.text.trim(),
        emailCtrl.text.trim(),
        passwordCtrl.text,
        phone: phone.isEmpty ? null : phone,
      ),
    );
    isLoading.value = false;

    result.fold((f) => AppDialog.showError(f.message), (user) {
      Get.find<AuthController>().setUser(user);
      Get.offAllNamed(AppRoutes.home);
    });
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
