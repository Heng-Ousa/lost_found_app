import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/login_controller.dart';
import 'password_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  LoginController get controller => Get.find<LoginController>();

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(LocaleKeys.email.tr),
        const SizedBox(height: 5),
        AppTextField(
          controller: controller.emailCtrl,
          label: null,
          hintText: LocaleKeys.loginEmailHint.tr,
          keyboardType: TextInputType.emailAddress,
          validator: FormValidator.email,
        ),
        const SizedBox(height: 12),
        _FieldLabel(LocaleKeys.password.tr),
        const SizedBox(height: 5),
        PasswordField(
          controller: controller.passwordCtrl,
          obscure: controller.obscure,
          validator: FormValidator.loginPassword,
          label: '',
          hintText: LocaleKeys.loginPasswordHint.tr,
          showVisibilityToggle: false,
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            LocaleKeys.forgotPassword.tr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Obx(
          () => AppButton(
            label: LocaleKeys.login.tr,
            isLoading: controller.isLoading.value,
            onPressed: () => controller.submit(_formKey),
          ),
        ),
      ],
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
