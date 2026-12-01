import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_button.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  static const _slides = [
    (
      title: LocaleKeys.onboardingWelcomeTitle,
      body: LocaleKeys.onboardingWelcomeBody,
      icon: Icons.waving_hand_outlined,
    ),
    (
      title: LocaleKeys.onboardingExploreTitle,
      body: LocaleKeys.onboardingExploreBody,
      icon: Icons.search_rounded,
    ),
    (
      title: LocaleKeys.onboardingAccountTitle,
      body: LocaleKeys.onboardingAccountBody,
      icon: Icons.account_circle_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: _slides.length,
                  onPageChanged: controller.onPageChanged,
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: MediaQuery.sizeOf(context).height * 0.6,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 76,
                              backgroundColor: theme.colorScheme.primary,
                              child: Icon(
                                slide.icon,
                                size: 72,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 40),
                            Text(
                              slide.title.tr,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              slide.body.tr,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => controller.currentPage.value < _slides.length - 1
                        ? TextButton(
                            onPressed: controller.isCompleting.value
                                ? null
                                : controller.skip,
                            child: Text(LocaleKeys.onboardingSkip.tr),
                          )
                        : const SizedBox(width: 64),
                  ),
                  Obx(
                    () => Row(
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: controller.currentPage.value == index ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: controller.currentPage.value == index
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 64),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => AppButton(
                  label:
                      (controller.currentPage.value == _slides.length - 1
                              ? LocaleKeys.onboardingGetStarted
                              : LocaleKeys.onboardingNext)
                          .tr,
                  onPressed: controller.next,
                  isLoading: controller.isCompleting.value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
