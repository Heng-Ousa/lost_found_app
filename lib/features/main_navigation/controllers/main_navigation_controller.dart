import 'package:get/get.dart';

class MainNavigationController extends GetxController {
  final selectedIndex = 0.obs;

  void selectTab(int index) => selectedIndex.value = index;

  void openSearch() => selectTab(1);
}
