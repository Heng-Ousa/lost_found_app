import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_keys.dart';
import '../controllers/password_recovery_controller.dart';

class PasswordRecoveryScreen extends GetView<PasswordRecoveryController> {
  const PasswordRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.forgotPassword.tr)),
    );
  }
}
