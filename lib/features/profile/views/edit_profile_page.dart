import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/profile/controllers/edit_profile_controller.dart';
import 'package:l_f_app/features/profile/widgets/user_avatar.dart';
import 'package:l_f_app/features/report_ui.dart' show heading, primaryAction;

class EditProfilePage extends GetView<EditProfileController> {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final profile = controller.profile;

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );

    InputDecoration decoration({String? hint}) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      errorMaxLines: 3,
      border: border(colors.outlineVariant),
      enabledBorder: border(colors.outlineVariant),
      disabledBorder: border(colors.outlineVariant),
      focusedBorder: border(colors.outline),
    );

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          color: colors.onSurfaceVariant,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('EDIT PROFILE', style: heading)),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Photo
                        Center(
                          child: Column(
                            children: [
                              Obx(() {
                                final picked = controller.photo.value;
                                return InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: controller.pickPhoto,
                                  child: Stack(
                                    children: [
                                      UserAvatar(
                                        name: profile.name,
                                        imageUrl: profile.profilePhotoUrl,
                                        previewBytes: picked?.bytes,
                                        size: 96,
                                      ),
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.black,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: colors.surface,
                                              width: 2,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.photo_camera_outlined,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              TextButton(
                                onPressed: controller.pickPhoto,
                                child: const Text('Change photo'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        label('FULL NAME'),
                        TextFormField(
                          controller: controller.nameController,
                          validator: controller.validateName,
                          textCapitalization: TextCapitalization.words,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 16),

                        label('EMAIL'),
                        TextFormField(
                          initialValue: profile.email,
                          enabled: false,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 16),

                        label('PHONE'),
                        TextFormField(
                          controller: controller.phoneController,
                          validator: controller.validatePhone,
                          keyboardType: TextInputType.phone,
                          decoration: decoration(hint: '+855 12 345 678'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Obx(() {
                final saving = controller.isSaving.value;
                return Column(
                  children: [
                    if (saving) const LinearProgressIndicator(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                      child: Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                foregroundColor: colors.onSurface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: saving ? null : Get.back,
                              child: const Text('Cancel'),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              style: primaryAction,
                              onPressed: saving ? null : controller.save,
                              child: Text(saving ? 'Saving…' : 'Save Changes'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
