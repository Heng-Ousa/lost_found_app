import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    _boot();
  }

  Future<void> _boot() async {
    final auth = Get.find<AuthController>();
    try {
      final onboardingDone =
          Get.find<LocalStorageService>().read<bool>(
            StorageKeys.onboardingDone,
          ) ??
          false;
      if (!onboardingDone) {
        Get.offAllNamed(AppRoutes.onboarding);
        return;
      }
      await auth.restoreSession();
    } on Exception catch (error) {
      Get.log('Session restoration failed: $error', isError: true);
      Get.offAllNamed(AppRoutes.login);
      AppDialog.showError(LocaleKeys.sessionRestoreError.tr);
      return;
    }
    Get.offAllNamed(auth.isLoggedIn ? AppRoutes.home : AppRoutes.login);
  }
}
