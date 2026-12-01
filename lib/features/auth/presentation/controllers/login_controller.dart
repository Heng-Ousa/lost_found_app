import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/usecases/login_usecase.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  final LoginUseCase _login;
  LoginController(this._login);

  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs;
  final obscure = true.obs;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final result =
        await _login(LoginParams(emailCtrl.text.trim(), passwordCtrl.text));
    isLoading.value = false;

    result.fold(
      (failure) => AppDialog.showError(failure.message),
      (user) {
        Get.find<AuthController>().setUser(user);
        Get.offAllNamed(AppRoutes.home);
      },
    );
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
