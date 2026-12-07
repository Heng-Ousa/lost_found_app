import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/password_recovery_controller.dart';

class PasswordRecoveryScreen extends GetView<PasswordRecoveryController> {
  const PasswordRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xff20241f),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 350),
              child: Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Obx(() {
                    final sent = controller.sent.value;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          (sent ? LocaleKeys.checkEmail : LocaleKeys.resetTitle)
                              .tr,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          (sent ? LocaleKeys.resetSent : LocaleKeys.resetPrompt)
                              .tr,
                        ),
                        if (!sent) ...[
                          const SizedBox(height: 14),
                          Form(
                            key: controller.formKey,
                            child: AppTextField(
                              controller: controller.email,
                              label: LocaleKeys.email.tr,
                              keyboardType: TextInputType.emailAddress,
                              validator: FormValidator.email,
                            ),
                          ),
                          if (controller.error.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              controller.error.value,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                          const SizedBox(height: 14),
                          AppButton(
                            label: LocaleKeys.sendResetLink.tr,
                            onPressed: controller.submit,
                            isLoading: controller.submitting.value,
                          ),
                        ],
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            (sent
                                    ? LocaleKeys.returnToLogin
                                    : LocaleKeys.cancelReset)
                                .tr,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
