import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/widgets/app_dialog.dart';
import 'package:l_f_app/core/widgets/app_dropdown.dart';
import 'package:l_f_app/core/widgets/app_text_field.dart';
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';
import 'package:l_f_app/features/item_report/widgets/image_preview_grid.dart';
import 'package:l_f_app/features/item_report/widgets/report_type_selector.dart';

class ItemReportPage extends GetView<ItemReportController> {
  const ItemReportPage({super.key});

  Future<void> _pickDateTime(BuildContext context) async {
    final now = DateTime.now();
    final initial = controller.selectedDateTime.value ?? now;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !context.mounted) return;

    final result = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (result.isAfter(DateTime.now())) {
      AppDialog.showError('Date and time cannot be in the future.');
      return;
    }

    controller.setDateTime(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text("Report an Item"),
      ),
      body: SafeArea(
        child: Form(
          key: controller.formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Obx(
                () => ReportTypeSelector(
                  selectedType: controller.reportType.value,
                  onChanged: controller.changeReportType,
                ),
              ),

              const SizedBox(height: 24),

              AppTextField(
                controller: controller.nameController,
                label: 'Item name',
                hintText: 'Black leather wallet',
                validator: controller.validateName,
              ),
              Obx(() {
                if (controller.isLoadingCategories.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.categoryError.value != null) {
                  return TextButton(
                    onPressed: controller.loadCategories,
                    child: const Text('Retry loading categories'),
                  );
                }

                if (controller.categories.isEmpty) {
                  return const Text('No categories available');
                }

                return AppDropdown<String>(
                  label: 'Category',
                  hintText: 'Select a category',
                  initialValue: controller.selectedCategoryId.value,
                  items: controller.categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      controller.selectCategory(value);
                    }
                  },
                  validator: controller.validateCategory,
                );
              }),
              AppTextField(
                controller: controller.brandController,
                hintText: "Apple,Samsung,Nokia",
                label: "Brand",
                validator: controller.validateBrand,
              ),
              AppTextField(
                controller: controller.colorController,
                label: 'Color',
                hintText: 'Black, White, Blue',
                validator: controller.validateColor,
              ),

              AppTextField(
                controller: controller.descriptionController,
                maxLines: 4,
                label: "Item description",
                validator: controller.validateDescription,
              ),
              Obx(() {
                final selected = controller.selectedDateTime.value;

                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDateTime(context),
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(
                          selected == null
                              ? 'Select date and time'
                              : '${MaterialLocalizations.of(context).formatMediumDate(selected)} '
                                    '${TimeOfDay.fromDateTime(selected).format(context)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (selected != null)
                      IconButton(
                        onPressed: controller.removeSelectedDateTime,
                        icon: const Icon(Icons.clear, color: Colors.redAccent),
                      ),
                  ],
                );
              }),
              Obx(() {
                if (controller.isLost) {
                  return AppTextField(
                    key: const ValueKey('reward'),
                    controller: controller.rewardController,
                    label: 'Reward amount',
                    hintText: '10.00',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: controller.validateReward,
                  );
                }

                return AppTextField(
                  key: const ValueKey('storage'),
                  controller: controller.storageLocationController,
                  label: 'Storage location',
                  hintText: 'RUPP security office',
                  validator: controller.validateStorageLocation,
                );
              }),

              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  AppDialog.showError(
                    'Map is not implemented yet.',
                    title: 'Location',
                  );
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('Select location'),
              ),
              Obx(() {
                return OutlinedButton.icon(
                  onPressed: controller.pickImages,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(
                    'Add photos (${controller.selectedImages.length}/10)',
                  ),
                );
              }),

              const SizedBox(height: 12),

              Obx(() {
                return ImagePreviewGrid(
                  images: controller.selectedImages.toList(),
                  onRemove: controller.removeImage,
                );
              }),

              const SizedBox(height: 16),
              Obx(() {
                final loading = controller.isSubmitting.value;

                return FilledButton(
                  onPressed: loading ? null : controller.submitReport,
                  child: loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit report'),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
