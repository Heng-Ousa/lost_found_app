import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Prevents logged-in users from seeing login/signup again.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    return auth.isLoggedIn ? const RouteSettings(name: AppRoutes.home) : null;
  }
}
