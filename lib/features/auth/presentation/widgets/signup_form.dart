import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/signup_controller.dart';

class SignupForm extends GetView<SignupController> {
  const SignupForm({super.key});

  @override
  Widget build(BuildContext context) => Form(
    key: controller.formKey,
    child: Column(
      children: [
        AppTextField(
          controller: controller.nameCtrl,
          label: LocaleKeys.name.tr,
          validator: (v) => FormValidator.required(v, LocaleKeys.name.tr),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: controller.emailCtrl,
          label: LocaleKeys.email.tr,
          keyboardType: TextInputType.emailAddress,
          validator: FormValidator.email,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: controller.passwordCtrl,
          label: LocaleKeys.password.tr,
          obscure: true,
          validator: FormValidator.password,
        ),
        const SizedBox(height: 24),
        Obx(
          () => AppButton(
            label: LocaleKeys.signup.tr,
            isLoading: controller.isLoading.value,
            onPressed: controller.submit,
          ),
        ),
      ],
    ),
  );
}
