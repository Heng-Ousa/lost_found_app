import 'package:get/get.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item/repositories/item_feed_repository.dart';
import 'package:l_f_app/features/item/services/item_feed_service.dart';
import 'package:l_f_app/features/item_report/repositories/category_repository.dart';
import 'package:l_f_app/features/item_report/services/category_service.dart';
import 'package:l_f_app/features/saved_item/controllers/saved_item_controller.dart';
import 'package:l_f_app/features/saved_item/repositories/saved_item_repository.dart';
import 'package:l_f_app/features/saved_item/services/saved_item_service.dart';

import '../controllers/main_navigation_controller.dart';

class MainNavigationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(MainNavigationController.new);

    Get.lazyPut<CategoryService>(
          () => CategoryService(Get.find()),
    );

    Get.lazyPut<CategoryRepository>(
          () => CategoryRepository(Get.find()),
    );

    Get.lazyPut<ItemFeedService>(
          () => ItemFeedService(Get.find()),
    );

    Get.lazyPut<ItemFeedRepository>(
          () => ItemFeedRepository(Get.find()),
    );

    Get.lazyPut<HomeController>(
          () => HomeController(
        Get.find(),
        Get.find(),
      ),
    );


    Get.lazyPut<SavedItemService>(
          () => SavedItemService(Get.find()),
    );

    Get.lazyPut<SavedItemRepository>(
          () => SavedItemRepository(Get.find()),
    );

    Get.lazyPut<SavedItemController>(
          () => SavedItemController(Get.find()),
    );
  }
}
