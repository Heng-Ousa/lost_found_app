import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/map/map_style.dart';

/// Read-only map with one pin. Taps are handled by the parent widget.
class MiniMap extends StatelessWidget {
  const MiniMap({super.key, required this.position, this.height = 110});

  final LatLng position;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: IgnorePointer(
        child: GoogleMap(
          // A new key rebuilds the map when the position changes.
          key: ValueKey(position),
          initialCameraPosition: CameraPosition(target: position, zoom: 16),
          style: kMapStyle,
          markers: {
            Marker(markerId: const MarkerId('pin'), position: position),
          },
          liteModeEnabled: defaultTargetPlatform == TargetPlatform.android,
          zoomControlsEnabled: false,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
        ),
      ),
    );
  }
}
