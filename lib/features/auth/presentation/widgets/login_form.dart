import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/login_controller.dart';
import 'password_field.dart';

class LoginForm extends GetView<LoginController> {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) => Form(
    key: controller.formKey,
    child: Column(
      children: [
        AppTextField(
          controller: controller.emailCtrl,
          label: LocaleKeys.email.tr,
          keyboardType: TextInputType.emailAddress,
          validator: FormValidator.email,
        ),
        const SizedBox(height: 16),
        PasswordField(
          controller: controller.passwordCtrl,
          obscure: controller.obscure,
          validator: FormValidator.loginPassword,
        ),
        const SizedBox(height: 24),
        Obx(() => AppButton(
              label: LocaleKeys.login.tr,
              isLoading: controller.isLoading.value,
              onPressed: controller.submit,
            )),
      ],
    ),
  );
}
