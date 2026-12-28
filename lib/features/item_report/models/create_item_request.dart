import '../../location/models/location_visibility.dart';

class CreateItemRequest {
  final String? clientRequestId;
  final String type;
  final String name;
  final String categoryId;
  final String? description;
  final String? brand;
  final String? color;
  final DateTime? dateTime;
  final double? rewardAmount;
  final String? storageLocation;
  final LocationVisibility locationVisibility;
  final double? locationLat;
  final double? locationLng;

  const CreateItemRequest({
    this.clientRequestId,
    required this.type,
    required this.name,
    required this.categoryId,
    this.description,
    this.brand,
    this.color,
    this.dateTime,
    this.rewardAmount,
    this.storageLocation,
    this.locationVisibility = LocationVisibility.approximate,
    this.locationLat,
    this.locationLng,
  });

  bool get sharesArea =>
      locationVisibility == LocationVisibility.approximate &&
      locationLat != null &&
      locationLng != null;

  Map<String, dynamic> toJson() {
    return {
      if (clientRequestId != null) 'clientRequestId': clientRequestId,
      'type': type,
      'name': name,
      'categoryId': categoryId,
      if (description != null) 'description': description,
      if (brand != null) 'brand': brand,
      if (color != null) 'color': color,
      if (dateTime != null) 'dateTime': dateTime!.toUtc().toIso8601String(),
      if (type == 'LOST' && rewardAmount != null) 'rewardAmount': rewardAmount,
      if (type == 'FOUND' && storageLocation != null)
        'storageLocation': storageLocation,
      'locationVisibility': sharesArea
          ? LocationVisibility.approximate.apiValue
          : LocationVisibility.hidden.apiValue,
      if (sharesArea) ...{
        'locationLat': locationLat,
        'locationLng': locationLng,
      },
    };
  }
}
