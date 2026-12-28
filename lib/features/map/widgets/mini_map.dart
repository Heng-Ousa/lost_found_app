import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:l_f_app/features/map/map_style.dart';
import '../report_area.dart';

/// Read-only public area preview. Taps are handled by the parent widget.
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
          key: ValueKey(areaCenter(position)),
          initialCameraPosition: CameraPosition(
            target: areaCenter(position),
            zoom: height < 140 ? 10.8 : 11.3,
          ),
          style: kMapStyle,
          circles: {
            reportArea(
              id: 'area',
              center: position,
              color: Colors.blue.shade800,
            ),
          },
          zoomControlsEnabled: false,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
        ),
      ),
    );
  }
}
