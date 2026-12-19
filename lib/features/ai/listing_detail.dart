import 'package:flutter/material.dart';
import '../item/models/item_model.dart';
import '../item/views/item_detail_page.dart';
import 'ai_api.dart';

void showListing(BuildContext context, Listing item) {
  if (item.raw['createdAt'] == null || item.raw['status'] == null) {
    openItem(context, item.id);
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ItemDetailPage(item: ItemModel.fromJson(item.raw)),
    ),
  );
}
