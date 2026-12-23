import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/features/help_feedback/controllers/help_feedback_controller.dart';
import 'package:l_f_app/features/report_ui.dart' show heading, primaryAction;

class HelpFeedbackPage extends GetView<HelpFeedbackController> {
  const HelpFeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final sectionStyle = heading.copyWith(fontSize: 14);

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.helpFeedback.tr.toUpperCase(), style: heading),
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // Search
              Obx(
                () => TextField(
                  controller: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: LocaleKeys.helpSearchHint.tr,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: controller.query.value.isEmpty
                        ? null
                        : IconButton(
                            onPressed: controller.clearSearch,
                            tooltip: LocaleKeys.clearSearch.tr,
                            icon: const Icon(Icons.close),
                          ),
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    border: border(colors.outlineVariant),
                    enabledBorder: border(colors.outlineVariant),
                    focusedBorder: border(colors.outline),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // FAQ
              Text(
                LocaleKeys.helpCommonQuestions.tr.toUpperCase(),
                style: sectionStyle,
              ),
              const SizedBox(height: 10),
              Obx(() {
                final faqs = controller.filteredFaqs;

                if (faqs.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text(LocaleKeys.helpNoResults.tr)),
                  );
                }

                return Card.outlined(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (var i = 0; i < faqs.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ExpansionTile(
                          key: PageStorageKey(faqs[i].question),
                          shape: const Border(),
                          collapsedShape: const Border(),
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          expandedAlignment: Alignment.centerLeft,
                          title: Text(
                            faqs[i].question,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          children: [Text(faqs[i].answer)],
                        ),
                      ],
                    ],
                  ),
                );
              }),
              const SizedBox(height: 28),

              // Feedback
              Text(
                LocaleKeys.helpSendFeedback.tr.toUpperCase(),
                style: sectionStyle,
              ),
              const SizedBox(height: 10),
              Form(
                key: controller.formKey,
                child: TextFormField(
                  controller: controller.messageController,
                  validator: controller.validateMessage,
                  minLines: 5,
                  maxLines: 8,
                  maxLength: HelpFeedbackController.maxMessageLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: LocaleKeys.helpFeedbackHint.tr,
                    filled: true,
                    fillColor: colors.surfaceContainerLowest,
                    errorMaxLines: 3,
                    border: border(colors.outlineVariant),
                    enabledBorder: border(colors.outlineVariant),
                    focusedBorder: border(colors.outline),
                  ),
                ),
              ),

              // Attachment preview
              Obx(() {
                final image = controller.attachment.value;
                if (image == null) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(image.path),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          cacheWidth: 160,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          image.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: controller.isSending.value
                            ? null
                            : controller.removeAttachment,
                        tooltip: LocaleKeys.helpRemoveImage.tr,
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                );
              }),

              Obx(() {
                final sending = controller.isSending.value;

                return Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          foregroundColor: colors.onSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: sending ? null : controller.pickImage,
                        icon: const Icon(Icons.image_outlined),
                        label: Text(LocaleKeys.helpAttach.tr),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        style: primaryAction,
                        onPressed: sending ? null : controller.send,
                        child: sending
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : Text(LocaleKeys.helpSend.tr),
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
