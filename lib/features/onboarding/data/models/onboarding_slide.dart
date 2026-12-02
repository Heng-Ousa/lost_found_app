class OnboardingSlide {
  const OnboardingSlide({
    required this.titleKey,
    required this.bodyKey,
    required this.icon,
    required this.isLocationStep,
    this.nextButtonKey,
  });

  final String titleKey;
  final String bodyKey;
  final String icon;
  final bool isLocationStep;
  final String? nextButtonKey;

  factory OnboardingSlide.fromJson(Map<String, dynamic> json) {
    const supportedIcons = {'location', 'map', 'chat', 'target'};
    final titleKey = json['titleKey'];
    final bodyKey = json['bodyKey'];
    final icon = json['icon'];
    final isLocationStep = json['isLocationStep'];
    final nextButtonKey = json['nextButtonKey'];

    if (titleKey is! String ||
        bodyKey is! String ||
        icon is! String ||
        !supportedIcons.contains(icon) ||
        isLocationStep is! bool ||
        (nextButtonKey != null && nextButtonKey is! String)) {
      throw const FormatException('Invalid onboarding slide data.');
    }

    return OnboardingSlide(
      titleKey: titleKey,
      bodyKey: bodyKey,
      icon: icon,
      isLocationStep: isLocationStep,
      nextButtonKey: nextButtonKey is String ? nextButtonKey : null,
    );
  }
}
