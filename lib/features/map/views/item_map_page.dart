import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/map/controllers/item_map_controller.dart';
import 'package:l_f_app/features/map/widgets/report_map.dart';
import 'package:l_f_app/features/report_ui.dart' show heading;

/// Full-screen map with [item] selected ("Open map" on the detail page).
class ItemMapPage extends StatefulWidget {
  const ItemMapPage({super.key, required this.item});

  final ItemModel item;

  @override
  State<ItemMapPage> createState() => _ItemMapPageState();
}

class _ItemMapPageState extends State<ItemMapPage> {
  late final ItemMapController _controller =
      Get.isRegistered<ItemMapController>()
      ? Get.find<ItemMapController>()
      : Get.put(ItemMapController(Get.find()));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.focus(widget.item);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.homeNearYou.tr.toUpperCase(), style: heading),
      ),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: ReportMap(),
        ),
      ),
    );
  }
}
