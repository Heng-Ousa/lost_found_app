import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/item/repositories/item_feed_repository.dart';
import 'package:l_f_app/features/item_report/models/category_model.dart';
import 'package:l_f_app/features/item_report/repositories/category_repository.dart';

class HomeController extends GetxController {
  final ItemFeedRepository _itemFeedRepository;
  final CategoryRepository _categoryRepository;

  HomeController(this._itemFeedRepository, this._categoryRepository);

  final categories = <CategoryModel>[].obs;
  final selectedCategoryId = RxnString();
  final isLoadingCategories = false.obs;
  final categoryError = RxnString();

  @override
  void onInit() {
    super.onInit();

    debugPrint('HomeController initialized');

    fetchCategories();
    fetchItems();
  }

  // Category
  Future<void> selectCategory(String? categoryId) async {
    if (selectedCategoryId.value == categoryId) return;

    if (isLoading.value || isLoadingMore.value) return;

    selectedCategoryId.value = categoryId;

    // Reset pagination
    _nextCursor = null;
    hasNext.value = false;

    // Clear previous category results
    items.clear();

    errorMessage.value = null;
    loadMoreError.value = null;

    await fetchItems();
  }

  Future<void> fetchCategories() async {
    if (isLoadingCategories.value) return;

    try {
      isLoadingCategories.value = true;
      categoryError.value = null;

      final result = await _categoryRepository.getCategories();

      if (isClosed) return;

      categories.assignAll(result);
    } catch (e) {
      debugPrint('Category error: $e');

      if (!isClosed) {
        categoryError.value = 'Failed to load categories';
      }
    } finally {
      if (!isClosed) {
        isLoadingCategories.value = false;
      }
    }
  }

  // Items/reports
  final items = <ItemModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  final hasNext = false.obs;

  String? _nextCursor;

  final isLoadingMore = false.obs;
  final loadMoreError = RxnString();

  static const int pageSize = 10;

  Future<void> fetchItems() async {
    debugPrint('fetchItems called');

    if (isLoading.value || isLoadingMore.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = null;
      loadMoreError.value = null;

      final result = await _itemFeedRepository.getItems(
        size: pageSize,
        categoryId: selectedCategoryId.value,
      );

      if (isClosed) return;

      items.assignAll(result.content);

      _nextCursor = result.nextCursor;
      hasNext.value = result.hasNext;

      debugPrint('Total items: ${items.length}');
      debugPrint('Has next: ${hasNext.value}');
      debugPrint('Next cursor: $_nextCursor');

      for (final item in items) {
        debugPrint('${item.name} - ${item.type}');
      }
    } on ApiException catch (e) {
      debugPrint('API ERROR: ${e.message}');
      debugPrint('STATUS CODE: ${e.statusCode}');

      _handleFetchError(e.message);
    } catch (e, stackTrace) {
      debugPrint('FETCH ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      _handleFetchError('Failed to load items');
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  void _handleFetchError(String message) {
    if (isClosed) return;

    if (items.isNotEmpty) {
      Get.snackbar(
        'Refresh failed',
        'Unable to refresh reports. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
      );
    } else {
      errorMessage.value = message;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value ||
        isLoadingMore.value ||
        !hasNext.value ||
        _nextCursor == null) {
      return;
    }

    try {
      isLoadingMore.value = true;
      loadMoreError.value = null;

      debugPrint('Loading next page...');

      final result = await _itemFeedRepository.getItems(
        size: pageSize,
        cursor: _nextCursor,
        categoryId: selectedCategoryId.value,
      );

      if (isClosed) return;

      items.addAll(result.content);

      _nextCursor = result.nextCursor;
      hasNext.value = result.hasNext;

      debugPrint('New items: ${result.content.length}');
      debugPrint('Total items: ${items.length}');
      debugPrint('Has next: ${hasNext.value}');
    } on ApiException catch (e) {
      debugPrint('Pagination API error: ${e.message}');

      if (!isClosed) {
        loadMoreError.value = e.message;
      }
    } catch (e) {
      debugPrint('Pagination error: $e');

      if (!isClosed) {
        loadMoreError.value = 'Failed to load more items';
      }
    } finally {
      if (!isClosed) {
        isLoadingMore.value = false;
      }
    }
  }
}
