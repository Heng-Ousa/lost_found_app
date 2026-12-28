import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../item/models/item_model.dart';

/// Match Math.round(value * 100) in Spring, including negative half steps.
LatLng areaCenter(LatLng point) {
  double rounded(double value) => (value * 100 + 0.5).floor() / 100;
  return LatLng(rounded(point.latitude), rounded(point.longitude));
}

LatLng reportCenter(ItemModel item) =>
    areaCenter(LatLng(item.locationLat!, item.locationLng!));

/// An 800 m radius covers the corners of a 0.01 degree cell.
Circle reportArea({
  required String id,
  required LatLng center,
  required Color color,
  bool selected = false,
  VoidCallback? onTap,
}) => Circle(
  circleId: CircleId(id),
  center: areaCenter(center),
  radius: 800,
  strokeWidth: selected ? 5 : 3,
  strokeColor: color,
  fillColor: color.withValues(alpha: selected ? 0.28 : 0.12),
  zIndex: selected ? 2 : 1,
  consumeTapEvents: onTap != null,
  onTap: onTap,
);
