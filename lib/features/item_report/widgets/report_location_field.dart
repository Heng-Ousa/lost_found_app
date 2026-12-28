import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../location/models/location_visibility.dart';
import '../../map/widgets/mini_map.dart';
import '../controllers/item_report_controller.dart';

class ReportLocationField extends StatelessWidget {
  const ReportLocationField({super.key, required this.controller});

  final ItemReportController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Obx(() {
      final visibility = controller.visibility.value;
      final hidden = visibility == LocationVisibility.hidden;
      final point = controller.location.value;
      final closed =
          controller.item != null && controller.item!.status != 'OPEN';
      final removing = controller.item?.hasLocation == true && point == null;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              'Report location (optional)',
              style: theme.textTheme.titleSmall,
            ),
            SegmentedButton<LocationVisibility>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: LocationVisibility.approximate,
                  label: Text('Approximate'),
                  icon: Icon(Icons.radar),
                ),
                ButtonSegment(
                  value: LocationVisibility.hidden,
                  label: Text('Hidden'),
                  icon: Icon(Icons.lock_outline),
                ),
              ],
              selected: {visibility},
              onSelectionChanged: (selection) {
                if (selection.single == LocationVisibility.hidden) {
                  controller.hideLocation();
                } else {
                  controller.visibility.value = selection.single;
                }
              },
            ),
            if (!hidden) ...[
              if (point != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: MiniMap(position: point, height: 156),
                ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: controller.pickLocation,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(point == null ? 'Pick on map' : 'Change area'),
                  ),
                  if (point != null)
                    TextButton(
                      onPressed: controller.hideLocation,
                      child: const Text('Remove'),
                    ),
                ],
              ),
            ],
            Text(
              removing
                  ? 'Saving will remove the saved coordinates from this report.'
                  : hidden || point == null
                  ? 'No location will be shared or saved.'
                  : closed
                  ? 'This area will appear only if you reopen the report.'
                  : 'Others see only the shaded area. The exact point is saved privately.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface,
              ),
            ),
            Text(
              'Use the place the item was lost or found. Keep home addresses and storage details out of public text and photos.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    });
  }
}
