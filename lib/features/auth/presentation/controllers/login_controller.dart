import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../app/config/app_config.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/usecases/login_usecase.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  final LoginUseCase _login;
  LoginController(this._login);

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs;
  final obscure = true.obs;

  Future<void> submit(GlobalKey<FormState> formKey) async {
    if (isLoading.value || !(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    final result = await _login(
      LoginParams(emailCtrl.text.trim(), passwordCtrl.text),
    );
    isLoading.value = false;

    result.fold((failure) => AppDialog.showError(failure.message), (user) {
      Get.find<AuthController>().setUser(user);
      Get.offAllNamed(AppRoutes.home);
    });
  }

  GoogleSignIn? _google;

  Future<void> signInWithGoogle() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final clientId = AppConfig.googleServerClientId;
      if (clientId.isEmpty) {
        AppDialog.showError(LocaleKeys.googleConfigMissing.tr);
        return;
      }
      final google = _google ??= GoogleSignIn(serverClientId: clientId);
      if (google.currentUser != null) await google.signOut();
      final account = await google.signIn();
      if (account == null || isClosed) return;
      final token = (await account.authentication).idToken;
      if (token == null || token.isEmpty) {
        AppDialog.showError(LocaleKeys.googleSignInFailed.tr);
        return;
      }
      final result = await Get.find<AuthRepository>().loginWithGoogle(token);
      if (isClosed) return;
      result.fold((failure) => AppDialog.showError(failure.message), (user) {
        Get.find<AuthController>().setUser(user);
        Get.offAllNamed(AppRoutes.home);
      });
    } catch (_) {
      if (!isClosed) AppDialog.showError(LocaleKeys.googleSignInFailed.tr);
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
