import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/location/controllers/location_controller.dart';
import 'package:l_f_app/features/location/models/location_result.dart';
import 'package:l_f_app/features/map/map_style.dart';
import 'package:l_f_app/features/report_ui.dart' show heading, primaryAction;

/// Drag the map under the centre pin, then confirm. Returns a [LatLng].
class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, this.initial});

  final LatLng? initial;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final LocationController _location = Get.find<LocationController>();
  late LatLng _center = _start();

  LatLng _start() {
    final initial = widget.initial;
    if (initial != null) return initial;

    final lat = _location.latitude.value;
    final lng = _location.longitude.value;
    if (lat != null && lng != null) return LatLng(lat, lng);

    return const LatLng(kDefaultLat, kDefaultLng);
  }

  @override
  Widget build(BuildContext context) {
    final locationReady = _location.status.value == LocationStatus.ready;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('PICK LOCATION', style: heading),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 16),
            style: kMapStyle,
            myLocationEnabled: locationReady,
            myLocationButtonEnabled: locationReady,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onCameraMove: (position) => _center = position.target,
          ),
          // The tip of the pin sits exactly on the map centre.
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -22),
                child: const Icon(Icons.location_on, size: 44),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: SafeArea(
              child: FilledButton(
                style: primaryAction,
                onPressed: () => Get.back<LatLng>(result: _center),
                child: const Text('Use this location'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
