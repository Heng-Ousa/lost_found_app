import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../data/models/onboarding_slide.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../location/controllers/location_controller.dart';

class OnboardingController extends GetxController {
  OnboardingController(this._storage, this._auth);

  static const _slidesAsset = 'assets/data/onboarding.json';

  final LocalStorageService _storage;
  final AuthController _auth;

  final pageController = PageController();
  final currentPage = 0.obs;
  final isCompleting = false.obs;
  final isLoadingSlides = true.obs;
  final slideLoadError = ''.obs;
  final slides = <OnboardingSlide>[].obs;
  bool _requestingLocation = false;

  void onPageChanged(int index) => currentPage.value = index;

  @override
  void onInit() {
    super.onInit();
    loadSlides();
  }

  Future<void> loadSlides() async {
    isLoadingSlides.value = true;
    slideLoadError.value = '';

    try {
      final raw = await rootBundle.loadString(_slidesAsset);
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('Onboarding data must be a list.');
      }

      final loadedSlides = decoded.map((item) {
        if (item is! Map) {
          throw const FormatException('Invalid onboarding slide data.');
        }
        return OnboardingSlide.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      if (loadedSlides.isEmpty) {
        throw const FormatException('Onboarding data cannot be empty.');
      }

      slides.assignAll(loadedSlides);
    } on Exception catch (error) {
      Get.log('Onboarding data could not be loaded: $error', isError: true);
      slideLoadError.value = error.toString();
    } finally {
      isLoadingSlides.value = false;
    }
  }

  Future<void> next() async {
    if (isCompleting.value || slides.isEmpty) return;
    if (currentPage.value == slides.length - 1) {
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

  Future<void> allowLocation() async {
    if (isCompleting.value || _requestingLocation) return;
    _requestingLocation = true;
    try {
      await Get.find<LocationController>().requestPermission();
    } finally {
      _requestingLocation = false;
    }
    await complete();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
