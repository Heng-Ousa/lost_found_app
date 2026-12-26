import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/map/views/item_map_page.dart';
import 'package:l_f_app/features/map/widgets/mini_map.dart';
import 'package:l_f_app/features/report_ui.dart' show yellow;

/// "Where it was reported" card for the item detail page.
class ItemLocationCard extends StatelessWidget {
  const ItemLocationCard({super.key, required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      clipBehavior: Clip.antiAlias,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: () => Get.to(() => ItemMapPage(item: item)),
        child: Column(
          children: [
            MiniMap(position: LatLng(item.locationLat!, item.locationLng!)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(child: Text('Where it was reported')),
                  Text(
                    'Open map',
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
  }
}
