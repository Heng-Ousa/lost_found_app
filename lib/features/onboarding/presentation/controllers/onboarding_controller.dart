import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class OnboardingController extends GetxController {
  OnboardingController(this._storage, this._auth);

  final LocalStorageService _storage;
  final AuthController _auth;

  static const pageCount = 3;
  final pageController = PageController();
  final currentPage = 0.obs;
  final isCompleting = false.obs;

  void onPageChanged(int index) => currentPage.value = index;

  Future<void> next() async {
    if (isCompleting.value) return;
    if (currentPage.value == pageCount - 1) {
      await complete();
      return;
    }

    await pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> skip() => complete();

  Future<void> complete() async {
    if (isCompleting.value) return;
    isCompleting.value = true;

    try {
      await _storage.write(StorageKeys.onboardingDone, true);
      await _auth.restoreSession();
      Get.offAllNamed(_auth.isLoggedIn ? AppRoutes.home : AppRoutes.login);
    } on Exception catch (error) {
      Get.log('Onboarding completion failed: $error', isError: true);
      Get.offAllNamed(AppRoutes.login);
      AppDialog.showError(LocaleKeys.onboardingCompletionError.tr);
    } finally {
      isCompleting.value = false;
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
