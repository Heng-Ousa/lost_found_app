import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../saved_item/widgets/bookmark_button.dart';
import '../../saved_item/controllers/saved_item_controller.dart';
import '../../item_report/bindings/item_report_binding.dart';
import '../../item_report/views/item_report_page.dart';
import '../../ai/ai_api.dart';
import '../../report_ui.dart';
import '../../main_navigation/chat/chat_tab.dart';
import '../controllers/home_controller.dart';
import '../models/item_model.dart';
import '../../map/controllers/item_map_controller.dart';
import '../../map/widgets/item_location_card.dart';

Stream<ItemModel> ownReports() async* {
  String? cursor;
  do {
    final response = await api.get(
      '/api/items/my/cursor',
      query: {'size': 100, 'cursor': ?cursor},
    );
    final page = response['data'];
    for (final row in page['content']) {
      yield ItemModel.fromJson(row);
    }
    cursor = page['hasNext'] == true ? page['nextCursor'] : null;
  } while (cursor != null);
}

Future<void> openItem(BuildContext context, String id) async {
  try {
    final result = await api.get('/api/items/$id');
    final item = ItemModel.fromJson(result['data']);
    if (context.mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailPage(item: item)),
      );
    }
  } catch (e) {
    if (context.mounted) notice(context, aiError(e));
  }
}

Future<void> refreshReports({String? changedId}) async {
  if (changedId != null && Get.isRegistered<ItemMapController>()) {
    Get.find<ItemMapController>().invalidate(changedId);
  }
  if (Get.isRegistered<HomeController>()) {
    await Get.find<HomeController>().fetchItems();
  }
  if (Get.isRegistered<SavedItemController>()) {
    await Get.find<SavedItemController>().loadSavedIds();
  }
  if (Get.isRegistered<ItemMapController>()) {
    await Get.find<ItemMapController>().load();
  }
}

class ItemDetailPage extends StatefulWidget {
  final ItemModel item;
  const ItemDetailPage({super.key, required this.item});
  @override
  State<ItemDetailPage> createState() => _Details();
}

class _Details extends State<ItemDetailPage> {
  late ItemModel item = widget.item;
  bool busy = false;
  int photo = 0;
  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> message(bool claim) => run(() async {
    final result = await api.post(
      '/api/conversations',
      data: {'itemId': item.id},
    );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversationPage(
          conversation: result['data'],
          draft: claim
              ? (item.isLost
                    ? 'I may have found your ${item.name}. Can we verify the details?'
                    : 'I think this ${item.name} is mine. How can I verify ownership?')
              : '',
        ),
      ),
    );
    if (mounted) await reload();
  });
  Future<void> reload() async {
    final latest = item.ownerId != null && item.ownerId == myId
        ? await ownReports().firstWhere((r) => r.id == item.id)
        : ItemModel.fromJson((await api.get('/api/items/${item.id}'))['data']);
    if (mounted) {
      setState(() {
        item = latest;
        photo = 0;
      });
    }
  }

  Future<void> manage(String action) => run(() async {
    final path = '/api/items/${item.id}';
    switch (action) {
      case 'Rebuild photo index':
        final response = await api.post('$path/image-embeddings');
        if (!mounted) return;
        final count = response['data'] as int;
        notice(
          context,
          count > 0
              ? 'Photo search updated for $count photo(s).'
              : 'No photos were indexed. Check your uploaded photos.',
        );
        return;
      case 'Edit':
        // Never save rounded public coordinates over the owner's original fix.
        await reload();
        if (!mounted) return;
        final updated = await Get.to<bool>(
          () => const ItemReportPage(),
          binding: ItemReportBinding(item),
        );
        if (updated != true) return;
      case 'Report':
        String reason = '';
        final submit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Report this listing'),
            content: TextField(
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Reason'),
              onChanged: (v) => reason = v.trim(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Send'),
              ),
            ],
          ),
        );
        if (submit != true) return;
        if (reason.isEmpty) {
          if (mounted) notice(context, 'Enter a reason.');
          return;
        }
        await api.post('$path/reports', data: {'reason': reason});
        if (mounted) notice(context, 'Sent for review.');
        return;
      case 'Delete':
        if (!await confirm(
          context,
          'Permanently delete this report?',
          'Delete',
        )) {
          return;
        }
        await api.delete(path);
        if (mounted) Navigator.pop(context);
        await refreshReports(changedId: item.id);
        return;
      default:
        if (!await confirm(context, '$action this report?', action)) return;
        await api.patch(
          '$path/status',
          data: {'status': action == 'Close' ? 'CLOSED' : 'OPEN'},
        );
    }
    await refreshReports(changedId: item.id);
    await reload();
  });

  @override
  Widget build(BuildContext context) {
    final mine = item.ownerId != null && item.ownerId == myId;
    final open = item.status == 'OPEN';
    final colors = Theme.of(context).colorScheme;
    final facts = {
      'Category': item.categoryName,
      'Color': item.color ?? '—',
      'Brand': item.brand ?? '—',
      if (item.isLost)
        'Reward': item.hasReward
            ? '\$${item.rewardAmount!.toStringAsFixed(2)}'
            : 'None',
      if (item.isFound && mine) 'Storage location': item.storageLocation ?? '—',
    };
    return Scaffold(
      appBar: AppBar(
        actions: [
          BookmarkButton(itemId: item.id),
          PopupMenuButton<String>(
            enabled: !busy,
            onSelected: manage,
            itemBuilder: (_) => [
              for (final label
                  in mine
                      ? [
                          'Edit',
                          if (item.isFound && open && item.hasPhotos)
                            'Rebuild photo index',
                          open ? 'Close' : 'Reopen',
                          'Delete',
                        ]
                      : ['Report'])
                PopupMenuItem(value: label, child: Text(label)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => run(reload),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (busy) const LinearProgressIndicator(),
            Stack(
              children: [
                SizedBox(
                  height: 225,
                  child: PageView.builder(
                    key: ValueKey(item),
                    itemCount: item.hasPhotos ? item.photoUrls.length : 1,
                    onPageChanged: (v) => setState(() => photo = v),
                    itemBuilder: (_, i) {
                      final image = AppNetworkImage(
                        imageUrl: item.hasPhotos ? item.photoUrls[i] : null,
                        width: double.infinity,
                        height: 225,
                        borderRadius: 0,
                        fit: BoxFit.contain,
                      );
                      return i == 0
                          ? Hero(tag: 'item-${item.id}', child: image)
                          : image;
                    },
                  ),
                ),
                if (item.hasPhotos)
                  Positioned(
                    bottom: 12,
                    right: 16,
                    child: Chip(
                      label: Text('${photo + 1} / ${item.photoUrls.length}'),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: heading.copyWith(fontSize: 25),
                        ),
                      ),
                      Chip(
                        backgroundColor: item.isLost ? Colors.black : yellow,
                        label: Text(
                          item.type,
                          style: TextStyle(
                            color: item.isLost ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${item.status} · ${MaterialLocalizations.of(context).formatMediumDate((item.dateTime ?? item.createdAt).toLocal())}',
                  ),
                  if (item.showsPublicArea) ItemLocationCard(item: item),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: LayoutBuilder(
                      builder: (_, box) => Wrap(
                        children: [
                          for (final f in facts.entries)
                            SizedBox(
                              width: box.maxWidth / 2,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      f.key,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                    Text(
                                      f.value,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const Text(
                    'DESCRIPTION',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(item.description ?? 'No description provided.'),
                  if (item.ownerName != null)
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      leading: Initials(item.ownerName!),
                      title: Text(item.ownerName!),
                      subtitle: Text('★ ${item.ownerRating ?? '—'} · Reporter'),
                      trailing: Text(shortDate(item.createdAt)),
                    ),
                  if (mine && open)
                    const Text(
                      'To mark a return, open the conversation with the person you handed the item to.',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 12,
            children: [
              if (mine)
                Expanded(
                  child: FilledButton(
                    style: primaryAction,
                    onPressed: busy ? null : () => manage('Edit'),
                    child: const Text('Edit report'),
                  ),
                )
              else if (open) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : () => message(false),
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: const Text('Message'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    style: primaryAction,
                    onPressed: busy ? null : () => message(true),
                    child: Text(item.isLost ? 'I found this' : 'This is mine'),
                  ),
                ),
              ] else
                Expanded(
                  child: Text(
                    'This report is ${item.status.toLowerCase()}.',
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
