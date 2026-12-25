import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_button.dart';
import '../widgets/onboarding_illustration.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingScreen extends GetView<OnboardingController> {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              SizedBox(
                height: 36,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Obx(
                    () =>
                        controller.isLoadingSlides.value ||
                            controller.slideLoadError.isNotEmpty
                        ? const SizedBox.shrink()
                        : TextButton(
                            onPressed: controller.isCompleting.value
                                ? null
                                : controller.skip,
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(LocaleKeys.onboardingSkip.tr),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingSlides.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.slideLoadError.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Could not load onboarding content.',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: controller.loadSlides,
                            child: Text(LocaleKeys.retry.tr),
                          ),
                        ],
                      ),
                    );
                  }

                  return PageView.builder(
                    controller: controller.pageController,
                    itemCount: controller.slides.length,
                    onPageChanged: controller.onPageChanged,
                    itemBuilder: (context, index) {
                      final slide = controller.slides[index];
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final maxIllustrationSize = screenHeight * 0.4;
                          final illustrationSize =
                              constraints.maxWidth < maxIllustrationSize
                              ? constraints.maxWidth
                              : maxIllustrationSize < 360
                              ? maxIllustrationSize
                              : 360.0;

                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: screenHeight * 0.11),
                                  Center(
                                    child: Container(
                                      width: illustrationSize,
                                      height: illustrationSize,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFAF9F6),
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(
                                          color: theme
                                              .colorScheme
                                              .outlineVariant
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: OnboardingIllustration(
                                        type: slide.icon,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 32),
                                  Obx(
                                    () => Row(
                                      children: List.generate(
                                        controller.slides.length,
                                        (index) => AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          width:
                                              controller.currentPage.value ==
                                                  index
                                              ? 13
                                              : 4,
                                          height: 3,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                controller.currentPage.value ==
                                                    index
                                                ? theme.colorScheme.onSurface
                                                : theme
                                                      .colorScheme
                                                      .outlineVariant,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height:
                                        screenHeight *
                                        (slide.isLocationStep ? 0.04 : 0.09),
                                  ),
                                  Text(
                                    slide.titleKey.tr,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    slide.bodyKey.tr,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.62),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 16),
              Obx(() {
                if (controller.isLoadingSlides.value ||
                    controller.slides.isEmpty ||
                    controller.slideLoadError.isNotEmpty) {
                  return const SizedBox.shrink();
                }

                final slide = controller.slides[controller.currentPage.value];
                if (slide.isLocationStep) {
                  return Column(
                    children: [
                      AppButton(
                        label: LocaleKeys.onboardingAllowLocation.tr,
                        onPressed: controller.allowLocation,
                        isLoading: controller.isCompleting.value,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton(
                          onPressed: controller.isCompleting.value
                              ? null
                              : controller.complete,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(LocaleKeys.onboardingNotNow.tr),
                        ),
                      ),
                    ],
                  );
                }

                return AppButton(
                  label: (slide.nextButtonKey ?? LocaleKeys.onboardingNext).tr,
                  onPressed: controller.next,
                  isLoading: controller.isCompleting.value,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
