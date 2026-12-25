import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/errors/api_exception.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/core/validators/form_validator.dart';
import 'package:l_f_app/core/widgets/app_dialog.dart';
import 'package:l_f_app/features/ai/ai_api.dart' show ItemPhoto;
import 'package:l_f_app/features/auth/domain/entities/user_entity.dart';
import 'package:l_f_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:l_f_app/features/profile/models/profile_model.dart';
import 'package:l_f_app/features/profile/repositories/profile_repository.dart';
import 'package:l_f_app/features/report_ui.dart' show myId;

class EditProfileController extends GetxController {
  final ProfileRepository _repository;
  final ProfileModel profile;

  EditProfileController(this._repository, this.profile);

  final formKey = GlobalKey<FormState>();
  late final nameController = TextEditingController(text: profile.name);
  late final phoneController = TextEditingController(text: profile.phone ?? '');

  /// Newly picked (and already validated) photo, not uploaded yet.
  final photo = Rxn<ItemPhoto>();
  final isSaving = false.obs;

  // Photo
  Future<void> pickPhoto() async {
    if (isSaving.value) return;

    try {
      final picked = await ItemPhoto.pick();
      if (picked != null) photo.value = picked;
    } on ApiException catch (e) {
      AppDialog.showError(e.message);
    } catch (e) {
      debugPrint('Profile photo error: $e');
      AppDialog.showError('Failed to select photo');
    }
  }

  // Validation
  String? validateName(String? value) {
    final error = FormValidator.required(value, LocaleKeys.name.tr);
    if (error != null) return error;
    if (value!.trim().length > 255) return 'Maximum 255 characters allowed';
    return null;
  }

  String? validatePhone(String? value) {
    final error = FormValidator.optionalPhone(value);
    if (error != null) return error;
    if ((value?.trim().length ?? 0) > 50) {
      return 'Maximum 50 characters allowed';
    }
    return null;
  }

  // Save
  Future<void> save() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    try {
      isSaving.value = true;

      final updated = await _repository.updateProfile(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        avatar: photo.value,
      );
      if (isClosed) return;

      // Keep the session and cached user in sync (name and avatar).
      if (myId == updated.id) {
        await Get.find<AuthController>().saveProfile(
          UserEntity(
            id: updated.id,
            email: updated.email,
            name: updated.name,
            avatar: updated.profilePhotoUrl,
          ),
        );
      }
      if (isClosed) return;

      Get.back(result: true);
    } on ApiException catch (e) {
      if (!isClosed) AppDialog.showError(e.message);
    } catch (e) {
      debugPrint('Save profile error: $e');
      if (!isClosed) {
        AppDialog.showError('Failed to save profile. Please try again.');
      }
    } finally {
      if (!isClosed) isSaving.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
