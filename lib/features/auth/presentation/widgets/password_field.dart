import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_text_field.dart';

class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final RxBool obscure;
  final String? Function(String?)? validator;
  final String? label;
  final String? hintText;
  final bool showVisibilityToggle;

  const PasswordField({
    super.key,
    required this.controller,
    required this.obscure,
    this.validator,
    this.label,
    this.hintText,
    this.showVisibilityToggle = true,
  });

  @override
  Widget build(BuildContext context) => Obx(() {
    final labelText = label ?? LocaleKeys.password.tr;
    return AppTextField(
      controller: controller,
      label: labelText.isEmpty ? null : labelText,
      hintText: hintText,
      obscure: obscure.value,
      validator: validator ?? FormValidator.password,
      suffix: showVisibilityToggle
          ? IconButton(
              icon: Icon(
                obscure.value ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () => obscure.toggle(),
            )
          : null,
    );
  });
}
