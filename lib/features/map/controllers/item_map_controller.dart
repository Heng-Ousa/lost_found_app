import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/item/repositories/item_feed_repository.dart';

/// Reports shown on the map. Shared by the Home map and the full-screen map.
class ItemMapController extends GetxController {
  final ItemFeedRepository _repository;

  ItemMapController(this._repository);

  static const int _pageSize = 100;
  static const int _maxPages = 3;

  final items = <ItemModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  final selectedId = RxnString();

  /// Report opened from "Open map". Kept even if the feed does not return it.
  ItemModel? _pinned;
  int _generation = 0;
  Worker? _categoryWorker;

  ItemModel? get selected {
    final id = selectedId.value;
    if (id == null) return null;
    return items.firstWhereOrNull((item) => item.id == id);
  }

  @override
  void onInit() {
    super.onInit();

    // Follow the category filter chosen on the Home list.
    if (Get.isRegistered<HomeController>()) {
      _categoryWorker = ever(
        Get.find<HomeController>().selectedCategoryId,
        (_) => load(),
      );
    }
    load();
  }

  @override
  void onClose() {
    _categoryWorker?.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final generation = ++_generation;

    try {
      isLoading.value = true;
      errorMessage.value = null;

      final categoryId = Get.isRegistered<HomeController>()
          ? Get.find<HomeController>().selectedCategoryId.value
          : null;

      final all = <ItemModel>[];
      String? cursor;
      var pages = 0;

      do {
        final page = await _repository.getItems(
          size: _pageSize,
          cursor: cursor,
          categoryId: categoryId,
        );
        if (isClosed || generation != _generation) return;
        all.addAll(page.content);
        cursor = page.hasNext ? page.nextCursor : null;
        pages++;
      } while (cursor != null && pages < _maxPages);

      if (isClosed) return;

      final located = all.where((item) => item.showsPublicArea).toList();
      final pinned = _pinned;
      if (pinned != null && all.any((item) => item.id == pinned.id)) {
        _pinned = null;
      } else if (pinned != null) {
        located.insert(0, pinned);
      }
      items.assignAll(located);

      if (selectedId.value != null && selected == null) {
        selectedId.value = null;
      }
    } on ApiException catch (e) {
      if (!isClosed && generation == _generation) {
        errorMessage.value = e.message;
      }
    } catch (e) {
      debugPrint('Map load error: $e');
      if (!isClosed && generation == _generation) {
        errorMessage.value = 'Failed to load the map';
      }
    } finally {
      if (!isClosed && generation == _generation) isLoading.value = false;
    }
  }

  void invalidate(String id) {
    ++_generation;
    isLoading.value = false;
    if (_pinned?.id == id) _pinned = null;
    if (selectedId.value == id) selectedId.value = null;
    items.removeWhere((item) => item.id == id);
  }

  void select(String id) => selectedId.value = id;

  void clearSelection() {
    _pinned = null;
    selectedId.value = null;
  }

  /// Selects [item], adding it to the map if the feed did not include it.
  void focus(ItemModel item) {
    if (!item.showsPublicArea) return;

    _pinned = item;
    if (!items.any((i) => i.id == item.id)) items.insert(0, item);
    selectedId.value = item.id;
  }
}
