import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/item_report/controllers/item_report_controller.dart';
import 'package:l_f_app/features/map/widgets/mini_map.dart';
import 'package:l_f_app/features/report_ui.dart' show yellow;

/// Replaces the old MapPreview placeholder in the report form.
class ReportLocationField extends StatelessWidget {
  const ReportLocationField({super.key, required this.controller});

  final ItemReportController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Obx(() {
      final position = controller.location.value;

      return Material(
        clipBehavior: Clip.antiAlias,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: InkWell(
          onTap: controller.pickLocation,
          child: Column(
            children: [
              if (position == null)
                Container(
                  height: 76,
                  width: double.infinity,
                  color: colors.surfaceContainerHigh,
                  alignment: Alignment.center,
                  child: const Icon(Icons.location_on, size: 36),
                )
              else
                MiniMap(position: position, height: 110),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Expanded(child: Text('Location')),
                    Text(
                      position == null ? 'Pick on map' : 'Change',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: yellow,
                        decorationThickness: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
