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
  late bool _picked = widget.initial != null;

  LatLng _start() {
    final initial = widget.initial;
    if (initial != null) return initial;

    // The reporter may be at home. GPS centering requires a deliberate tap.

    return const LatLng(kDefaultLat, kDefaultLng);
  }

  @override
  Widget build(BuildContext context) {
    final locationReady = _location.status.value == LocationStatus.ready;

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('INCIDENT LOCATION', style: heading),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _center,
              zoom: widget.initial == null ? 12 : 16,
            ),
            style: kMapStyle,
            myLocationEnabled: locationReady,
            myLocationButtonEnabled: locationReady,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onCameraMove: (position) {
              _center = position.target;
              if (mounted && !_picked && _center != _start()) {
                setState(() => _picked = true);
              }
            },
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
                onPressed: _picked
                    ? () => Get.back<LatLng>(result: _center)
                    : null,
                child: Text(
                  _picked
                      ? 'Use this location'
                      : 'Move the map to place the pin',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
