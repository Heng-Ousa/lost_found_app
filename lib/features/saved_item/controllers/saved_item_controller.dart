import 'package:get/get.dart';
import 'package:l_f_app/features/saved_item/models/saved_item_model.dart';
import 'package:l_f_app/features/saved_item/repositories/saved_item_repository.dart';

class SavedItemController extends GetxController {
  final SavedItemRepository _repository;

  SavedItemController(this._repository);

  @override
  void onInit() {
    super.onInit();
    loadSavedIds();
  }

  final savedItems = <SavedItemModel>[].obs;
  final savedIds = <String>{}.obs;
  final pendingIds = <String>{}.obs;

  final isLoading = false.obs;
  final errorMessage = RxnString();

  bool isSaved(String itemId) {
    return savedIds.contains(itemId);
  }

  bool isPending(String itemId) {
    return pendingIds.contains(itemId);
  }

  void _setSaved(String itemId, bool saved) {
    if (saved) {
      savedIds.add(itemId);
    } else {
      savedIds.remove(itemId);
    }
  }

  Future<void> toggleSave(String itemId) async {
    if (isPending(itemId) || isLoading.value || errorMessage.value != null) {
      return;
    }

    final wasSaved = isSaved(itemId);

    pendingIds.add(itemId);

    // Optimistic update
    _setSaved(itemId, !wasSaved);

    try {
      if (wasSaved) {
        await _repository.unsaveItem(itemId);

        if (isClosed) return;

        savedItems.removeWhere(
              (record) => record.item.id == itemId,
        );
      } else {
        final savedItem = await _repository.saveItem(itemId);

        if (isClosed) return;

        savedItems.removeWhere(
              (record) => record.item.id == itemId,
        );

        savedItems.insert(0, savedItem);
      }
    } catch (e) {
      if (isClosed) return;

      // Rollback
      _setSaved(itemId, wasSaved);

      Get.snackbar(
        'Update failed',
        'Unable to update saved items. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (!isClosed) {
        pendingIds.remove(itemId);
      }
    }
  }

  Future<void> loadSavedIds() async {
    if (isLoading.value || pendingIds.isNotEmpty) return;

    try {
      isLoading.value = true;
      errorMessage.value = null;

      final records = <SavedItemModel>[];
      String? cursor;

      do {
        final result = await _repository.getSavedItems(
          size: 100,
          cursor: cursor,
        );

        if (isClosed) return;

        records.addAll(result.content);

        cursor = result.nextCursor;
      } while (cursor != null);

      savedItems.assignAll(records);
      savedIds.assignAll(
        records.map((record) => record.item.id),
      );
    } catch (e) {
      if (!isClosed) {
        errorMessage.value = 'Failed to load saved items';
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }
}
