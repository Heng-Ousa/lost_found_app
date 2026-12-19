import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/saved_item/controllers/saved_item_controller.dart';

class BookmarkButton extends GetView<SavedItemController> {
  final String itemId;

  const BookmarkButton({
    super.key,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final saved = controller.isSaved(itemId);
      final pending = controller.isPending(itemId);
      final loading = controller.isLoading.value;
      final hasError = controller.errorMessage.value != null;

      if (loading) {
        return const SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          ),
        );
      }

      if (hasError) {
        return IconButton(
          onPressed: controller.loadSavedIds,
          tooltip: 'Retry loading saved items',
          icon: const Icon(Icons.refresh),
        );
      }

      return IconButton(
        onPressed: pending
            ? null
            : () => controller.toggleSave(itemId),
        tooltip: saved ? 'Remove bookmark' : 'Save item',
        icon: Icon(
          saved
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          color: saved
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    });
  }
}