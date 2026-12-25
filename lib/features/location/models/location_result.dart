enum LocationStatus {
  /// Nothing requested yet.
  idle,

  /// Reading the position or looking up the area name.
  loading,

  /// Position found.
  ready,

  /// Permission not granted (the user can still be asked).
  denied,

  /// Permission permanently denied: only the system settings can fix it.
  deniedForever,

  /// Location services (GPS) are switched off on the device.
  serviceOff,

  /// Something else went wrong (timeout, no position).
  error,
}

class AreaResult {
  final LocationStatus status;

  /// Human readable area, for example "Phnom Penh · Boeng Keng Kang".
  /// Null if the position was found but the name lookup failed.
  final String? area;
  final double? latitude;
  final double? longitude;

  const AreaResult(this.status, {this.area, this.latitude, this.longitude});
}
