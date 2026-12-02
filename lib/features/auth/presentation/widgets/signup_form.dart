import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/signup_controller.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();

  SignupController get controller => Get.find<SignupController>();

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel(LocaleKeys.fullName.tr),
        const SizedBox(height: 5),
        AppTextField(
          controller: controller.nameCtrl,
          label: null,
          hintText: LocaleKeys.fullNameHint.tr,
          validator: (v) => FormValidator.required(v, LocaleKeys.fullName.tr),
        ),
        const SizedBox(height: 10),
        _FieldLabel(LocaleKeys.email.tr),
        const SizedBox(height: 5),
        AppTextField(
          controller: controller.emailCtrl,
          label: null,
          hintText: LocaleKeys.loginEmailHint.tr,
          keyboardType: TextInputType.emailAddress,
          validator: FormValidator.email,
        ),
        const SizedBox(height: 10),
        _FieldLabel(LocaleKeys.phoneOptional.tr),
        const SizedBox(height: 5),
        AppTextField(
          controller: controller.phoneCtrl,
          label: null,
          hintText: LocaleKeys.phoneHint.tr,
          keyboardType: TextInputType.phone,
          validator: FormValidator.optionalPhone,
        ),
        const SizedBox(height: 10),
        _FieldLabel(LocaleKeys.password.tr),
        const SizedBox(height: 5),
        AppTextField(
          controller: controller.passwordCtrl,
          obscure: true,
          validator: FormValidator.password,
          label: null,
          hintText: LocaleKeys.loginPasswordHint.tr,
        ),
        const SizedBox(height: 8),
        const _TermsAgreement(),
        const SizedBox(height: 12),
        Obx(
          () => AppButton(
            label: LocaleKeys.createAccountButton.tr,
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

class _TermsAgreement extends StatelessWidget {
  const _TermsAgreement();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormField<bool>(
      initialValue: false,
      validator: (accepted) =>
          accepted == true ? null : LocaleKeys.termsAcceptanceRequired.tr,
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 30,
                height: 24,
                child: Checkbox(
                  value: state.value ?? false,
                  onChanged: (value) {
                    state.didChange(value ?? false);
                    if (state.hasError && value == true) state.validate();
                  },
                  activeColor: theme.colorScheme.primary,
                  checkColor: theme.colorScheme.onPrimary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text.rich(
                    TextSpan(
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      children: [
                        TextSpan(text: '${LocaleKeys.termsConsentPrefix.tr} '),
                        TextSpan(
                          text: LocaleKeys.terms.tr,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: ' ${LocaleKeys.andThe.tr} '),
                        TextSpan(
                          text: LocaleKeys.privacyPolicy.tr,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (state.errorText != null)
            Padding(
              padding: const EdgeInsets.only(left: 36, top: 2),
              child: Text(
                state.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
