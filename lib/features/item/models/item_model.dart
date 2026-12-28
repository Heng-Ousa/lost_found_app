import '../../location/models/location_visibility.dart';
import 'package:l_f_app/features/item_report/models/category_model.dart';

class ItemModel {
  final String? ownerId, ownerName, returnedAt, confirmedAt;
  final num? ownerRating;
  final String id;
  final String name;
  final String type;
  final String status;
  final String? description;
  final String? brand;
  final String? color;
  final List<String> photoUrls;
  final CategoryModel? category;
  final DateTime createdAt;
  final DateTime? dateTime;
  final double? rewardAmount;
  final String? storageLocation;
  final double? locationLat, locationLng;
  final LocationVisibility locationVisibility;
  const ItemModel({
    this.ownerId,
    this.ownerName,
    this.ownerRating,
    this.returnedAt,
    this.confirmedAt,
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.photoUrls,
    required this.createdAt,
    this.description,
    this.brand,
    this.color,
    this.category,
    this.dateTime,
    this.rewardAmount,
    this.storageLocation,
    this.locationVisibility = LocationVisibility.approximate,
    this.locationLat,
    this.locationLng,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    // Legacy responses omitted visibility. Unknown explicit values fail closed.
    final visible =
        !json.containsKey('locationVisibility') ||
        json['locationVisibility'] == LocationVisibility.approximate.apiValue;
    final lat = (json['locationLat'] as num?)?.toDouble();
    final lng = (json['locationLng'] as num?)?.toDouble();
    final valid =
        visible &&
        lat != null &&
        lng != null &&
        lat.abs() <= 90 &&
        lng.abs() <= 180;
    return ItemModel(
      ownerId: json['owner']?['id'],
      ownerName: json['owner']?['name'],
      ownerRating: json['owner']?['ratingAvg'],
      returnedAt: json['returnedAt'],
      confirmedAt: json['returnConfirmedAt'],
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      description: json['description'] as String?,
      brand: json['brand'] as String?,
      color: json['color'] as String?,
      photoUrls: List<String>.from(json['photoUrls'] ?? []),
      category: json['category'] == null
          ? null
          : CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dateTime: json['dateTime'] == null
          ? null
          : DateTime.parse(json['dateTime'] as String),
      rewardAmount: (json['rewardAmount'] as num?)?.toDouble(),
      storageLocation: json['storageLocation'] as String?,
      locationVisibility: valid
          ? LocationVisibility.approximate
          : LocationVisibility.hidden,
      locationLat: valid ? lat : null,
      locationLng: valid ? lng : null,
    );
  }

  bool get isLost => type == 'LOST';

  bool get isFound => type == 'FOUND';

  String? get thumbnail => photoUrls.isEmpty ? null : photoUrls.first;

  bool get hasPhotos => photoUrls.isNotEmpty;

  bool get hasReward => (rewardAmount ?? 0) > 0;

  String get categoryName => category?.name ?? 'Unknown';

  bool get hasLocation =>
      locationVisibility == LocationVisibility.approximate &&
      locationLat != null &&
      locationLng != null;

  bool get showsPublicArea => status == 'OPEN' && hasLocation;
}
