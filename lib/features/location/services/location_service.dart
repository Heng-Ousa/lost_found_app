import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:l_f_app/features/location/models/location_result.dart';
import 'package:flutter/widgets.dart' show Locale;

/// Thin wrapper around permission, GPS and reverse geocoding.
/// Coordinates stay on the device; nothing here calls the backend.
class LocationService {
  double distanceMeters(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2);

  /// Asks for the "while in use" permission if it has not been decided yet.
  Future<LocationPermission> requestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }

  Future<AreaResult> getArea({
    bool requestPermission = false,
    String? localeIdentifier,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const AreaResult(LocationStatus.serviceOff);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      return const AreaResult(LocationStatus.deniedForever);
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      return const AreaResult(LocationStatus.denied);
    }

    final position = await _position();
    if (position == null) return const AreaResult(LocationStatus.error);

    final area = await _areaName(position, localeIdentifier);
    return AreaResult(
      LocationStatus.ready,
      area: area,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  // Low accuracy is enough for a neighbourhood and saves battery.
  Future<Position?> _position() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      debugPrint('Current position failed: $e');
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  Future<String?> _areaName(Position position, String? localeIdentifier) async {
    try {
      final locale = localeIdentifier == null
          ? null
          : Locale(
              localeIdentifier.split('_').first,
              localeIdentifier.contains('_')
                  ? localeIdentifier.split('_').last
                  : null,
            );

      final geocodingService = geocoding.Geocoding(locale: locale);

      final marks = await geocodingService.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (marks.isEmpty) return null;

      return _format(marks.first);
    } catch (e) {
      debugPrint('Reverse geocoding failed: $e');
      return null;
    }
  }

  String? _clean(String? value) {
    final text = value?.trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  /// "City · District", for example "Phnom Penh · Boeng Keng Kang".
  String? _format(geocoding.Placemark p) {
    final city =
        _clean(p.locality) ??
        _clean(p.subAdministrativeArea) ??
        _clean(p.administrativeArea);
    final district = _clean(p.subLocality);

    final parts = <String>[
      ?city,
      if (district != null && district != city) district,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
