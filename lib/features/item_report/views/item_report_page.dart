import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/item_report_controller.dart';
import '../widgets/report_type_selector.dart';
import '../../report_ui.dart';
import '../widgets/report_location_field.dart';

class ItemReportPage extends GetView<ItemReportController> {
  const ItemReportPage({super.key});

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final initial = controller.selectedDateTime.value ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: initial.year < 1900 ? initial : DateTime(1900),
      lastDate: now,
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time != null && context.mounted) {
      controller.setDateTime(
        DateTime(date.year, date.month, date.day, time.hour, time.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final colors = Theme.of(context).colorScheme;
    final editing = c.item != null;
    InputDecoration decoration(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    );
    Widget field(
      String label,
      TextEditingController input,
      FormFieldValidator<String> validate, {
      int lines = 1,
      bool amount = false,
    }) => TextFormField(
      key: ObjectKey(input),
      controller: input,
      validator: validate,
      decoration: decoration(label),
      minLines: lines,
      maxLines: lines,
      keyboardType: amount
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      onChanged: (_) => c.feedback.value = '',
    );
    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: Text(editing ? 'EDIT REPORT' : 'REPORT AN ITEM', style: heading),
      ),
      body: SafeArea(
        child: Obx(() {
          final busy = c.busyAI.value || c.isSubmitting.value;
          final date = c.selectedDateTime.value;
          final category = c.selectedCategoryId.value;
          return AbsorbPointer(
            absorbing: busy,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: Form(
                      key: c.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          if (!editing)
                            ReportTypeSelector(
                              selectedType: c.reportType.value,
                              onChanged: c.changeReportType,
                            )
                          else
                            Text(c.item!.type, style: heading),
                          if (editing && c.item!.hasPhotos)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Replace existing photos (${c.item!.photoUrls.length})',
                              ),
                              subtitle: const Text(
                                'Otherwise new photos are added.',
                              ),
                              value: c.replacePhotos.value,
                              onChanged: (v) => c.replacePhotos.value = v,
                            ),
                          SizedBox(
                            height: 94,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                SizedBox(
                                  width: 94,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      foregroundColor: colors.onSurface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: c.pickImages,
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.add_a_photo_outlined),
                                        SizedBox(height: 6),
                                        Text('Add photo'),
                                      ],
                                    ),
                                  ),
                                ),
                                for (
                                  int i = 0;
                                  i < c.selectedImages.length;
                                  i++
                                )
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Stack(
                                        children: [
                                          Image.file(
                                            File(c.selectedImages[i].path),
                                            width: 94,
                                            height: 94,
                                            fit: BoxFit.cover,
                                            cacheWidth: 240,
                                          ),
                                          Positioned(
                                            right: 0,
                                            child: IconButton.filledTonal(
                                              onPressed: () => c.removeImage(i),
                                              tooltip: 'Remove photo',
                                              icon: const Icon(
                                                Icons.close,
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (c.selectedImages.isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => c.assist(photo: true),
                              icon: const Icon(Icons.auto_awesome),
                              label: const Text(
                                'Suggest details from first photo',
                              ),
                            ),
                          field('Item name', c.nameController, c.validateName),
                          if (c.isLoadingCategories.value)
                            const LinearProgressIndicator()
                          else if (c.categoryError.value != null ||
                              c.categories.isEmpty)
                            OutlinedButton(
                              onPressed: c.loadCategories,
                              child: const Text('Reload categories'),
                            )
                          else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 10,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: DropdownButtonFormField<String>(
                                    key: ValueKey(category),
                                    isExpanded: true,
                                    initialValue:
                                        c.categories.any(
                                          (v) => v.id == category,
                                        )
                                        ? category
                                        : null,
                                    decoration: decoration('Category'),
                                    items: [
                                      for (final v in c.categories)
                                        DropdownMenuItem(
                                          value: v.id,
                                          child: Text(
                                            v.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) c.selectCategory(v);
                                    },
                                    validator: c.validateCategory,
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: field(
                                    'Color',
                                    c.colorController,
                                    c.validateColor,
                                  ),
                                ),
                              ],
                            ),
                          field(
                            'Brand (optional)',
                            c.brandController,
                            c.validateBrand,
                          ),
                          field(
                            'Description',
                            c.descriptionController,
                            c.validateDescription,
                            lines: 3,
                          ),
                          ReportLocationField(controller: c),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 10,
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => pickDate(context),
                                  child: InputDecorator(
                                    decoration: decoration('Date').copyWith(
                                      suffixIcon: const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 17,
                                      ),
                                    ),
                                    child: Text(
                                      date == null
                                          ? 'Select'
                                          : '${MaterialLocalizations.of(context).formatShortDate(date)}\n${TimeOfDay.fromDateTime(date).format(context)}',
                                    ),
                                  ),
                                ),
                              ),
                              if (c.isLost)
                                Expanded(
                                  child: field(
                                    r'Reward ($, optional)',
                                    c.rewardController,
                                    c.validateReward,
                                    amount: true,
                                  ),
                                ),
                            ],
                          ),
                          if (c.isFound)
                            field(
                              'Storage location (private, optional)',
                              c.storageLocationController,
                              c.validateStorageLocation,
                            ),
                          TextButton.icon(
                            onPressed: () => c.assist(photo: false),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: const Text('Check report text'),
                          ),
                          if (c.feedback.isNotEmpty) Text(c.feedback.value),
                        ],
                      ),
                    ),
                  ),
                ),
                if (busy) const LinearProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: primaryAction,
                      onPressed: c.submitReport,
                      child: Text(
                        c.isSubmitting.value
                            ? 'Saving…'
                            : c.busyAI.value
                            ? 'Checking…'
                            : editing
                            ? 'Save changes'
                            : 'Submit report',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
