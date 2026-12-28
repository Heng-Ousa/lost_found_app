import '../../ai/ai_api.dart';
import '../../location/models/location_visibility.dart';
import '../../item/models/item_model.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/core/widgets/app_dialog.dart';
import 'package:l_f_app/features/item_report/models/category_model.dart';
import 'package:l_f_app/features/item_report/models/create_item_request.dart';
import 'package:l_f_app/features/item_report/repositories/category_repository.dart';
import 'package:l_f_app/features/item_report/repositories/item_repository.dart';
import 'package:l_f_app/features/item_report/validators/image_validator.dart';
import 'package:uuid/uuid.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/map/views/location_picker_page.dart';

enum ReportType { lost, found }

class ItemReportController extends GetxController {
  final CategoryRepository _categoryRepository;
  final ItemRepository _itemRepository;

  //Idempotency
  final Uuid _uuid = const Uuid();
  String? _clientRequestId;

  ItemReportController(
    this._categoryRepository,
    this._itemRepository, {
    this.item,
  });
  final ItemModel? item;
  final replacePhotos = false.obs;
  final busyAI = false.obs;
  final feedback = ''.obs;

  Future<void> assist({required bool photo}) async {
    if (busyAI.value || isSubmitting.value) return;
    busyAI.value = true;
    feedback.value = '';
    try {
      final api = AiApi();
      if (!photo) {
        final title = nameController.text.trim();
        if (title.isEmpty) {
          feedback.value = 'Enter an item name first.';
          return;
        }
        final review = await api.moderate(
          title,
          descriptionController.text.trim(),
        );
        if (!isClosed) {
          feedback.value = [
            review['decision'],
            review['reason'],
          ].whereType<String>().join(' - ');
        }
        return;
      }
      final file = await ItemPhoto.fromFile(selectedImages.first);
      final suggestion = await api.suggest(file, [
        for (final c in categories) {'id': c.id, 'name': c.name},
      ]);
      if (isClosed) return;
      final fields = {
        'name': nameController,
        'description': descriptionController,
        'brand': brandController,
        'color': colorController,
      };
      for (final field in fields.entries) {
        final value = suggestion[field.key];
        if (value is String && field.value.text.trim().isEmpty) {
          field.value.text = value.trim();
        }
      }
      final id = suggestion['categoryId'];
      if (id is String && categories.any((c) => c.id == id)) {
        selectedCategoryId.value ??= id;
      }
      feedback.value = 'Review the suggested details before submitting.';
    } catch (e) {
      if (!isClosed) feedback.value = aiError(e);
    } finally {
      if (!isClosed) busyAI.value = false;
    }
  }

  int get existingCount =>
      replacePhotos.value ? 0 : item?.photoUrls.length ?? 0;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final brandController = TextEditingController();
  final descriptionController = TextEditingController();
  final colorController = TextEditingController();
  final rewardController = TextEditingController();
  final storageLocationController = TextEditingController();

  final reportType = ReportType.lost.obs;
  final isSubmitting = false.obs;

  //date time
  final selectedDateTime = Rxn<DateTime>();

  void setDateTime(DateTime dateTime) {
    selectedDateTime.value = dateTime;
  }

  void removeSelectedDateTime() {
    selectedDateTime.value = null;
  }

  void changeReportType(ReportType type) {
    if (item != null) return;
    reportType.value = type;
    feedback.value = '';
    if (isLost) {
      storageLocationController.clear();
    } else {
      rewardController.clear();
    }
  }

  // Category
  final categories = <CategoryModel>[].obs;
  final isLoadingCategories = false.obs;
  final categoryError = RxnString();
  final selectedCategoryId = RxnString();

  void selectCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
  }

  //Image picker
  final ImagePicker _imagePicker = ImagePicker();
  final selectedImages = <XFile>[].obs;
  static const int maxImages = 10;

  //Color
  String? validateColor(String? value) {
    if (value == null) return null;

    if (value.trim().length > 50) {
      return 'Maximum 50 characters allowed';
    }

    return null;
  }

  //Reward
  String? validateReward(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final amount = double.tryParse(value.trim());

    if (amount == null || !amount.isFinite) {
      return 'Enter a valid amount';
    }

    if (amount < 0) {
      return 'Reward cannot be negative';
    }

    return null;
  }

  String? validateStorageLocation(String? value) {
    if (value == null) return null;

    if (value.trim().length > 255) {
      return 'Maximum 255 characters allowed';
    }

    return null;
  }

  final location = Rxn<LatLng>();
  final visibility = LocationVisibility.approximate.obs;

  void hideLocation() {
    location.value = null;
    visibility.value = LocationVisibility.hidden;
  }

  Future<void> pickLocation() async {
    final picked = await Get.to<LatLng>(
      () => LocationPickerPage(initial: location.value),
    );
    if (picked != null && !isClosed) {
      location.value = picked;
      visibility.value = LocationVisibility.approximate;
    }
  }

  Future<void> pickImages() async {
    try {
      final remaining = maxImages - existingCount - selectedImages.length;

      if (remaining <= 0) {
        AppDialog.showError('You can select up to $maxImages images');
        return;
      }

      final images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (images.isEmpty) return;

      final validImages = <XFile>[];
      final errors = <String>[];

      for (final image in images) {
        final error = await ImageValidator.validate(image);

        if (error != null) {
          errors.add('${image.name}: $error');
          continue;
        }

        if (validImages.length >= remaining) {
          errors.add('${image.name}: Image limit exceeded');
          continue;
        }

        validImages.add(image);
      }

      if (validImages.isNotEmpty) {
        selectedImages.addAll(validImages);
      }

      if (errors.isNotEmpty) {
        AppDialog.showError(
          errors.join('\n'),
          title: 'Some images were rejected',
        );
      }
    } catch (e) {
      debugPrint('Image selection error: $e');

      AppDialog.showError('Failed to select images');
    }
  }

  void removeImage(int index) {
    selectedImages.removeAt(index);
  }

  void resetForm() {
    _clientRequestId = null;
    visibility.value = LocationVisibility.approximate;
    reportType.value = ReportType.lost;
    selectedCategoryId.value = null;
    isSubmitting.value = false;
    selectedDateTime.value = null;
    location.value = null;
    colorController.clear();
    rewardController.clear();
    storageLocationController.clear();
    nameController.clear();
    brandController.clear();
    descriptionController.clear();
    selectedImages.clear();
  }

  bool get isLost => reportType.value == ReportType.lost;

  bool get isFound => reportType.value == ReportType.found;

  Future<void> submitReport() async {
    if (isSubmitting.value || busyAI.value) return;
    if (existingCount + selectedImages.length > maxImages) {
      AppDialog.showError('Only 10 photos are allowed.');
      return;
    }

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final categoryId = selectedCategoryId.value;

    if (categoryId == null) {
      AppDialog.showError('Please select a category');
      return;
    }

    try {
      isSubmitting.value = true;
      _clientRequestId ??= _uuid.v4();
      final request = CreateItemRequest(
        clientRequestId: _clientRequestId,
        type: reportType.value.name.toUpperCase(),
        name: nameController.text.trim(),
        categoryId: categoryId,
        brand: _optionalText(brandController.text),
        color: _optionalText(colorController.text),
        description: _optionalText(descriptionController.text),
        dateTime: selectedDateTime.value,
        rewardAmount: isLost
            ? double.tryParse(rewardController.text.trim())
            : null,
        storageLocation: isFound
            ? _optionalText(storageLocationController.text)
            : null,
        locationVisibility: visibility.value,
        locationLat: location.value?.latitude,
        locationLng: location.value?.longitude,
      );

      await _itemRepository.createItem(
        request,
        selectedImages.toList(),
        id: item?.id,
        replace: replacePhotos.value,
      );

      if (isClosed) return;

      Get.back(result: true);
    } on ApiException catch (e) {
      if (!isClosed) {
        AppDialog.showError(e.message);
      }
    } catch (e) {
      debugPrint('Submit report error: $e');

      if (!isClosed) {
        AppDialog.showError('Failed to submit report. Please try again.');
      }
    } finally {
      if (!isClosed) {
        isSubmitting.value = false;
      }
    }
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Item name is required';
    }

    if (value.trim().length > 255) {
      return 'Maximum 255 characters allowed';
    }

    return null;
  }

  String? validateBrand(String? value) {
    if (value == null) return null;

    if (value.trim().length > 100) {
      return "Maximum 100 characters allowed";
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null) return null;
    if (value.trim().length > 10000) {
      return "Maximum 10000 characters allowed";
    }

    return null;
  }

  Future<void> loadCategories() async {
    if (isLoadingCategories.value) return;
    try {
      isLoadingCategories.value = true;
      categoryError.value = null;

      final result = await _categoryRepository.getCategories();

      categories.assignAll(result);
    } catch (e) {
      categoryError.value = 'Failed to load categories';
      debugPrint('Category loading error: $e');
    } finally {
      isLoadingCategories.value = false;
    }
  }

  String? validateCategory(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a category';
    }

    return null;
  }

  String? _optionalText(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  @override
  void onInit() {
    super.onInit();
    final original = item;
    if (original != null) {
      reportType.value = original.isLost ? ReportType.lost : ReportType.found;
      nameController.text = original.name;
      brandController.text = original.brand ?? '';
      colorController.text = original.color ?? '';
      descriptionController.text = original.description ?? '';
      selectedCategoryId.value = original.category?.id;
      selectedDateTime.value = original.dateTime?.toLocal();
      rewardController.text = original.rewardAmount?.toString() ?? '';
      storageLocationController.text = original.storageLocation ?? '';
      visibility.value = original.locationVisibility;
      if (original.hasLocation) {
        location.value = LatLng(original.locationLat!, original.locationLng!);
      }
    }
    loadCategories();
  }

  @override
  void onClose() {
    nameController.dispose();
    brandController.dispose();
    descriptionController.dispose();
    colorController.dispose();
    rewardController.dispose();
    storageLocationController.dispose();

    super.onClose();
  }
}
