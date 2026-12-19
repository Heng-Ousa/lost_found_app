import 'package:get/get.dart';
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';
import 'package:l_f_app/features/item_report/repositories/category_repository.dart';
import 'package:l_f_app/features/item_report/repositories/item_repository.dart';
import 'package:l_f_app/features/item_report/services/category_service.dart';
import 'package:l_f_app/features/item_report/services/item_service.dart';

class ItemReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryService>(
          () => CategoryService(Get.find()),
    );

    Get.lazyPut<CategoryRepository>(
          () => CategoryRepository(Get.find()),
    );

    Get.lazyPut<ItemService>(
          () => ItemService(Get.find()),
    );

    Get.lazyPut<ItemRepository>(
          () => ItemRepository(Get.find()),
    );

    Get.lazyPut<ItemReportController>(
          () => ItemReportController(
        Get.find(),
        Get.find(),
      ),
    );
  }
}