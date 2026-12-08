import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'ai_api.dart';

void showListing(BuildContext context, Listing item) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(
              [item.type, item.category].where((s) => s.isNotEmpty).join(' · '),
            ),
            if (item.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(item.description),
              ),
            for (final url in item.photos)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CachedNetworkImage(
                  imageUrl: url,
                  height: 180,
                  memCacheWidth: 720,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
