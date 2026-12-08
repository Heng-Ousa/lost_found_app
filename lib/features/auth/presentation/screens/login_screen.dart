import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/constants/app_colors.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_brand_header.dart';
import '../widgets/login_form.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 420,
                  minHeight: constraints.maxHeight > 32
                      ? constraints.maxHeight - 32
                      : 0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthBrandHeader(
                      titleKey: LocaleKeys.brandTitle,
                      subtitleKey: LocaleKeys.brandTagline,
                    ),
                    const SizedBox(height: 26),
                    const LoginForm(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            LocaleKeys.or.tr,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: Obx(() {
                        final busy = controller.isLoading.value;
                        return OutlinedButton(
                          onPressed:
                              busy ||
                                  kIsWeb ||
                                  defaultTargetPlatform !=
                                      TargetPlatform.android
                              ? null
                              : controller.signInWithGoogle,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            disabledForegroundColor:
                                theme.colorScheme.onSurface,
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CustomPaint(
                                  painter: _GoogleMarkPainter(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(LocaleKeys.googleContinue.tr),
                            ],
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          LocaleKeys.newHere.tr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.toNamed(AppRoutes.signup),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.onSurface,
                            padding: const EdgeInsets.only(left: 5),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            LocaleKeys.register.tr,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                              decorationThickness: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  static const _colors = [
    Color(0xFF4285F4),
    Color(0xFF34A853),
    Color(0xFFFBBC05),
    Color(0xFFEA4335),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = size.shortestSide * 0.2;
    final radius = size.shortestSide * 0.37;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const gap = 0.06;

    for (var index = 0; index < _colors.length; index++) {
      final paint = Paint()
        ..color = _colors[index]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      final startAngle = -math.pi / 4 + index * math.pi / 2 + gap;
      canvas.drawArc(rect, startAngle, math.pi / 2 - gap * 2, false, paint);
    }

    final barHeight = strokeWidth * 0.62;
    final bar = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        center.dx - strokeWidth * 0.12,
        center.dy - barHeight / 2,
        center.dx + radius + strokeWidth / 2,
        center.dy + barHeight / 2,
      ),
      Radius.circular(barHeight / 2),
    );
    canvas.drawRRect(bar, Paint()..color = _colors.first);
  }

  @override
  bool shouldRepaint(_GoogleMarkPainter oldDelegate) => false;
}
