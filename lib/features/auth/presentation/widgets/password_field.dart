import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/validators/form_validator.dart';
import '../../../../core/widgets/app_text_field.dart';

class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final RxBool obscure;
  final String? Function(String?)? validator;

  const PasswordField({
    super.key,
    required this.controller,
    required this.obscure,
    this.validator,
  });

  @override
  Widget build(BuildContext context) => Obx(
        () => AppTextField(
          controller: controller,
          label: LocaleKeys.password.tr,
          obscure: obscure.value,
          validator: validator ?? FormValidator.password,
          suffix: IconButton(
            icon: Icon(obscure.value ? Icons.visibility_off : Icons.visibility),
            onPressed: () => obscure.toggle(),
          ),
        ),
      );
}
