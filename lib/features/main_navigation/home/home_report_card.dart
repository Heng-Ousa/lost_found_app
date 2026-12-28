import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/widgets/app_network_image.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/saved_item/widgets/bookmark_button.dart';
import '../../location/controllers/location_controller.dart';
import '../../map/report_area.dart';
import '../../../core/localization/locale_keys.dart';
import '../../report_ui.dart' show yellow;

class HomeReportCard extends StatelessWidget {
  const HomeReportCard({super.key, required this.report});

  final ItemModel report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final date = (report.dateTime ?? report.createdAt).toLocal();
    final subtitle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontSize: 12,
      height: 1.35,
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'item-${report.id}',
            child: AppNetworkImage(
              imageUrl: report.thumbnail,
              width: 72,
              height: 72,
              borderRadius: 13,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  report.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 16,
                    height: 1.22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  report.categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: subtitle,
                ),
                Obx(() {
                  final center = report.showsPublicArea
                      ? reportCenter(report)
                      : null;
                  final distance = Get.find<LocationController>().distanceTo(
                    center?.latitude,
                    center?.longitude,
                  );
                  final dateText = MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(date);
                  return Text(
                    distance == null ? dateText : '$dateText · ~$distance',
                    style: subtitle?.copyWith(fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                }),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              HomeStatusBadge(isFound: report.isFound),
              SizedBox.square(
                dimension: 48,
                child: BookmarkButton(itemId: report.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomeStatusBadge extends StatelessWidget {
  const HomeStatusBadge({super.key, required this.isFound});

  final bool isFound;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(minWidth: 45, maxWidth: 72),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isFound ? yellow : const Color(0xFF171717),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        (isFound ? LocaleKeys.homeFound : LocaleKeys.homeLost).tr.toUpperCase(),
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: isFound ? Colors.black : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 10,
          height: 1.3,
          letterSpacing: 0.25,
        ),
      ),
    );
  }
}
