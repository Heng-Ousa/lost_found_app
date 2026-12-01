import 'package:get/get.dart';

import 'bindings/global_binding.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() => GlobalBinding().dependencies();
}
