import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/core/widgets/app_network_image.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/item/views/item_detail_page.dart';
import 'package:l_f_app/features/location/controllers/location_controller.dart';
import 'package:l_f_app/features/location/models/location_result.dart';
import 'package:l_f_app/features/main_navigation/home/home_report_card.dart'
    show HomeStatusBadge;
import 'package:l_f_app/features/map/controllers/item_map_controller.dart';
import 'package:l_f_app/features/map/map_style.dart';
import 'package:l_f_app/features/map/widgets/marker_icons.dart';
import 'package:l_f_app/features/report_ui.dart' show yellow;

/// Google Map with all located reports. Used by Home ("Map") and by the
/// full-screen "Open map" page.
class ReportMap extends StatefulWidget {
  const ReportMap({super.key});

  @override
  State<ReportMap> createState() => _ReportMapState();
}

class _ReportMapState extends State<ReportMap> {
  final ItemMapController _map = Get.find<ItemMapController>();
  final LocationController _location = Get.find<LocationController>();

  GoogleMapController? _googleMap;
  MarkerIcons? _icons;
  late final Worker _selectWorker;
  late final Worker _locationWorker;
  bool _centeredOnUser = false;

  @override
  void initState() {
    super.initState();

    MarkerIcons.create().then((icons) {
      if (mounted) setState(() => _icons = icons);
    });

    _selectWorker = ever(_map.selectedId, (_) => _moveToSelected());
    _locationWorker = ever(_location.latitude, (_) => _centerOnUser());
  }

  @override
  void dispose() {
    _selectWorker.dispose();
    _locationWorker.dispose();
    super.dispose();
  }

  void _moveToSelected() {
    final item = _map.selected;
    if (item == null || !item.hasLocation) return;

    _googleMap?.animateCamera(
      CameraUpdate.newLatLng(LatLng(item.locationLat!, item.locationLng!)),
    );
  }

  void _centerOnUser() {
    final lat = _location.latitude.value;
    final lng = _location.longitude.value;
    if (_centeredOnUser || lat == null || lng == null) return;
    if (_map.selected != null) return;

    _centeredOnUser = true;
    _googleMap?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15));
  }

  LatLng _initialTarget() {
    final item = _map.selected;
    if (item != null && item.hasLocation) {
      return LatLng(item.locationLat!, item.locationLng!);
    }

    final lat = _location.latitude.value;
    final lng = _location.longitude.value;
    if (lat != null && lng != null) {
      _centeredOnUser = true;
      return LatLng(lat, lng);
    }

    if (_map.items.isNotEmpty) {
      final first = _map.items.first;
      return LatLng(first.locationLat!, first.locationLng!);
    }
    return const LatLng(kDefaultLat, kDefaultLng);
  }

  Set<Marker> _markers() {
    final icons = _icons;
    if (icons == null) return {};

    final selectedId = _map.selectedId.value;
    return {
      for (final item in _map.items)
        Marker(
          markerId: MarkerId(item.id),
          position: LatLng(item.locationLat!, item.locationLng!),
          icon: icons.forItem(
            isFound: item.isFound,
            selected: item.id == selectedId,
          ),
          onTap: () => _map.select(item.id),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: Obx(
              () => GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _initialTarget(),
                  zoom: 15,
                ),
                style: kMapStyle,
                markers: _markers(),
                // Keeps the Google logo clear of the bottom card.
                padding: const EdgeInsets.only(bottom: 96),
                myLocationEnabled:
                    _location.status.value == LocationStatus.ready,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  _googleMap = controller;
                  _moveToSelected();
                },
                onTap: (_) => _map.clearSelection(),
              ),
            ),
          ),
          const Positioned(top: 12, left: 12, child: _Legend()),
          Positioned(
            top: 56,
            left: 12,
            right: 12,
            child: Obx(() {
              final error = _map.errorMessage.value;
              if (error != null) {
                return _Banner(
                  text: error,
                  actionLabel: LocaleKeys.retry.tr,
                  onAction: _map.load,
                );
              }
              if (!_map.isLoading.value && _map.items.isEmpty) {
                return const _Banner(text: 'No reports with a location yet.');
              }
              return const SizedBox.shrink();
            }),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Obx(
              () => _map.isLoading.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Obx(() {
              final item = _map.selected;
              if (item == null) return const SizedBox.shrink();
              return _SelectedCard(item: item);
            }),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  Widget _entry(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1.5),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            _entry(Colors.black, LocaleKeys.homeLost.tr),
            _entry(yellow, LocaleKeys.homeFound.tr),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(text)),
            if (actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.item});

  final ItemModel item;

  Widget _thumb(ColorScheme colors) {
    if (item.hasPhotos) {
      return AppNetworkImage(
        imageUrl: item.thumbnail,
        width: 52,
        height: 52,
        borderRadius: 12,
      );
    }
    final name = item.name.trim();
    final initials = name.isEmpty
        ? '?'
        : name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        initials,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Get.to(() => ItemDetailPage(item: item)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _thumb(colors),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() {
                  final distance = Get.find<LocationController>().distanceTo(
                    item.locationLat,
                    item.locationLng,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        distance == null
                            ? item.categoryName
                            : '${item.categoryName} · $distance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(width: 8),
              HomeStatusBadge(isFound: item.isFound),
            ],
          ),
        ),
      ),
    );
  }
}
