import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/usecases/signup_usecase.dart';
import 'auth_controller.dart';

class SignupController extends GetxController {
  final SignupUseCase _signup;
  SignupController(this._signup);

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final isLoading = false.obs;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final result = await _signup(SignupParams(
        nameCtrl.text.trim(), emailCtrl.text.trim(), passwordCtrl.text));
    isLoading.value = false;

    result.fold(
      (f) => AppDialog.showError(f.message),
      (user) {
        Get.find<AuthController>().setUser(user);
        Get.offAllNamed(AppRoutes.home);
      },
    );
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
