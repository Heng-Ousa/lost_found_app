import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/features/location/controllers/location_controller.dart';
import 'package:l_f_app/features/location/models/location_result.dart';

/// "Your area" + pin + the real area name, for the Home header.
class HomeAreaLabel extends StatefulWidget {
  const HomeAreaLabel({super.key, this.compact = false, this.onTap});
  final VoidCallback? onTap;

  /// Hides the small "Your area" caption.
  final bool compact;

  @override
  State<HomeAreaLabel> createState() => _HomeAreaLabelState();
}

class _HomeAreaLabelState extends State<HomeAreaLabel> {
  final LocationController controller = Get.find<LocationController>();

  @override
  void initState() {
    super.initState();
    // After the first frame, so no reactive state changes during build.
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.refresh());
  }

  void _handleTap() {
    final onTap = widget.onTap;
    if (onTap == null || controller.needsAttention) {
      controller.onHeaderTap(); // ask for permission / open settings / refresh
      return;
    }
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: _handleTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.compact) ...[
            Text(
              LocaleKeys.homeYourArea.tr,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
          ],
          Obx(() {
            final loading = controller.status.value == LocationStatus.loading;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: colorScheme.onSurface,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    controller.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (loading) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
