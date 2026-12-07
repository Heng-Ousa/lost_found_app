import 'package:get/get.dart';
import 'package:l_f_app/features/auth/presentation/controllers/login_controller.dart';
import 'package:l_f_app/features/auth/presentation/controllers/password_recovery_controller.dart';
import 'package:l_f_app/features/auth/presentation/controllers/signup_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginController(Get.find()));
    Get.lazyPut(() => PasswordRecoveryController(Get.find()));
    Get.lazyPut(() => SignupController(Get.find()));
  }
}
