import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/constants/storage_keys.dart';
import 'package:l_f_app/core/localization/locale_keys.dart';
import 'package:l_f_app/core/storage/local_storage_service.dart';
import 'package:l_f_app/features/location/models/location_result.dart';
import 'package:l_f_app/features/location/services/location_service.dart';

/// App-wide holder of the user's current area. Registered in GlobalBinding.
class LocationController extends GetxController with WidgetsBindingObserver {
  final LocationService _service;
  final LocalStorageService _storage;

  LocationController(this._service, this._storage);

  final status = LocationStatus.idle.obs;
  final area = RxnString();

  // Kept for later features such as distance on report cards.
  final latitude = Rxn<double>();
  final longitude = Rxn<double>();

  bool get isBusy => status.value == LocationStatus.loading;

  /// Text for the Home header.
  String get label {
    switch (status.value) {
      case LocationStatus.denied:
        return LocaleKeys.locationEnable.tr;
      case LocationStatus.deniedForever:
      case LocationStatus.serviceOff:
        return LocaleKeys.locationTurnOn.tr;
      case LocationStatus.ready:
        return area.value ?? LocaleKeys.locationCurrent.tr;
      case LocationStatus.error:
        return area.value ?? LocaleKeys.locationUnavailable.tr;
      case LocationStatus.idle:
      case LocationStatus.loading:
        return area.value ?? LocaleKeys.locationLocating.tr;
    }
  }

  @override
  void onInit() {
    super.onInit();
    // Show the last known area immediately while a fresh one is loading.
    area.value = _storage.read<String>(StorageKeys.lastArea);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// Coming back from the system settings should pick up the new state.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    const retryable = {
      LocationStatus.denied,
      LocationStatus.deniedForever,
      LocationStatus.serviceOff,
    };
    if (retryable.contains(status.value)) refresh();
  }

  /// Only asks for the permission (used by the onboarding "Allow location").
  Future<void> requestPermission() async {
    try {
      await _service.requestPermission();
    } catch (e) {
      debugPrint('Location permission error: $e');
    }
  }

  @override
  Future<void> refresh({bool requestPermission = false}) async {
    if (isBusy) return;
    status.value = LocationStatus.loading;

    try {
      final result = await _service.getArea(
        requestPermission: requestPermission,
        localeIdentifier: Get.locale?.toString(),
      );
      if (isClosed) return;

      if (result.status == LocationStatus.ready) {
        latitude.value = result.latitude;
        longitude.value = result.longitude;
        area.value = result.area;
        if (result.area != null) {
          await _storage.write(StorageKeys.lastArea, result.area);
        }
      }
      status.value = result.status;
    } catch (e) {
      debugPrint('Location refresh error: $e');
      if (!isClosed) status.value = LocationStatus.error;
    }
  }

  /// Tapping the header: ask, open settings, or just retry.
  Future<void> onHeaderTap() async {
    switch (status.value) {
      case LocationStatus.denied:
        await refresh(requestPermission: true);
      case LocationStatus.deniedForever:
        await _service.openAppSettings();
      case LocationStatus.serviceOff:
        await _service.openLocationSettings();
      default:
        await refresh();
    }
  }

  bool get needsAttention => const {
    LocationStatus.denied,
    LocationStatus.deniedForever,
    LocationStatus.serviceOff,
  }.contains(status.value);

  /// "0.8 km", or null when either position is unknown.
  String? distanceTo(double? lat, double? lng) {
    // Read both observables first so Obx always tracks them.
    final myLat = latitude.value;
    final myLng = longitude.value;
    if (myLat == null || myLng == null || lat == null || lng == null) {
      return null;
    }
    final km = _service.distanceMeters(myLat, myLng, lat, lng) / 1000;
    if (km < 0.1) return '<0.1 km';
    return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
  }
}
