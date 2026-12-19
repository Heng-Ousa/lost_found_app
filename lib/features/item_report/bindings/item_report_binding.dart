import 'package:get/get.dart';
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';
import 'package:l_f_app/features/item_report/repositories/category_repository.dart';
import 'package:l_f_app/features/item_report/repositories/item_repository.dart';
import 'package:l_f_app/features/item_report/services/category_service.dart';
import 'package:l_f_app/features/item_report/services/item_service.dart';

import '../../item/models/item_model.dart';

class ItemReportBinding extends Bindings {
  final ItemModel? item;
  ItemReportBinding([this.item]);
  @override
  void dependencies() {
    Get.lazyPut<CategoryService>(() => CategoryService(Get.find()));

    Get.lazyPut<CategoryRepository>(() => CategoryRepository(Get.find()));

    Get.lazyPut<ItemService>(() => ItemService(Get.find()));

    Get.lazyPut<ItemRepository>(() => ItemRepository(Get.find()));

    Get.lazyPut<ItemReportController>(
      () => ItemReportController(Get.find(), Get.find(), item: item),
    );
  }
}
