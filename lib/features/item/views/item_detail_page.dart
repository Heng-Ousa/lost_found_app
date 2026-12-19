import 'package:flutter/material.dart';
import 'package:l_f_app/core/widgets/app_network_image.dart';
import 'package:l_f_app/features/item/models/item_model.dart';
import 'package:l_f_app/features/saved_item/widgets/bookmark_button.dart';

class ItemDetailPage extends StatelessWidget {
  final ItemModel item;

  const ItemDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item details'),
        actions: [BookmarkButton(itemId: item.id)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Hero(
              tag: 'item-${item.id}',
              child: AppNetworkImage(
                imageUrl: item.thumbnail,
                width: double.infinity,
                height: 250,
                borderRadius: 16,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: item.photoUrls.skip(1).map((image) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AppNetworkImage(
                      imageUrl: image,
                      width: 75,
                      height: 75,
                      fit: BoxFit.contain,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
