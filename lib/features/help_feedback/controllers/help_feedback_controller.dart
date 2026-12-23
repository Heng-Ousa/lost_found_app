import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/core/widgets/app_dialog.dart';
import 'package:l_f_app/features/help_feedback/models/faq_item.dart';
import 'package:l_f_app/features/help_feedback/repositories/feedback_repository.dart';
import 'package:l_f_app/features/item_report/validators/image_validator.dart';

class HelpFeedbackController extends GetxController {
  final FeedbackRepository _repository;

  HelpFeedbackController(this._repository);

  static const int maxMessageLength = 2000;

  final formKey = GlobalKey<FormState>();
  final searchController = TextEditingController();
  final messageController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  final query = ''.obs;
  final attachment = Rxn<XFile>();
  final isSending = false.obs;

  // FAQ search
  List<FaqItem> get filteredFaqs {
    final text = query.value.trim().toLowerCase();
    if (text.isEmpty) return faqItems;

    return faqItems
        .where(
          (faq) =>
              faq.question.toLowerCase().contains(text) ||
              faq.answer.toLowerCase().contains(text),
        )
        .toList();
  }

  void onSearchChanged(String value) => query.value = value;

  void clearSearch() {
    searchController.clear();
    query.value = '';
  }

  // Attachment
  Future<void> pickImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );
      if (image == null) return;

      final error = await ImageValidator.validate(image);
      if (error != null) {
        AppDialog.showError(error, title: LocaleKeys.helpImageRejected.tr);
        return;
      }

      attachment.value = image;
    } catch (e) {
      debugPrint('Feedback image error: $e');
      AppDialog.showError(LocaleKeys.helpImageFailed.tr);
    }
  }

  void removeAttachment() => attachment.value = null;

  // Validation
  String? validateMessage(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) return LocaleKeys.helpMessageRequired.tr;
    if (text.length > maxMessageLength) {
      return LocaleKeys.helpMessageTooLong.trParams({
        'max': '$maxMessageLength',
      });
    }
    return null;
  }

  // Submit
  Future<void> send() async {
    if (isSending.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    try {
      isSending.value = true;

      await _repository.sendFeedback(
        messageController.text,
        image: attachment.value,
      );
      if (isClosed) return;

      messageController.clear();
      attachment.value = null;

      Get.snackbar(
        LocaleKeys.helpThanksTitle.tr,
        LocaleKeys.helpThanksBody.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on ApiException catch (e) {
      if (isClosed) return;

      // The backend endpoint may not be deployed yet.
      final unavailable = e.statusCode == 404 || e.statusCode == 405;
      AppDialog.showError(
        unavailable ? LocaleKeys.helpUnavailable.tr : e.message,
      );
    } catch (e) {
      debugPrint('Send feedback error: $e');
      if (!isClosed) {
        AppDialog.showError(LocaleKeys.helpSendFailed.tr);
      }
    } finally {
      if (!isClosed) isSending.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
