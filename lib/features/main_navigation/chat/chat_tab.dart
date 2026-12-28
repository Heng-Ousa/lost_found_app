import 'chat_events.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../ai/ai_api.dart';
import '../../item/views/item_detail_page.dart';
import '../../report_ui.dart';

Json peer(Json c) => c['userA']['id'] == myId ? c['userB'] : c['userA'];

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Text('Talk directly with the person who reported the item.'),
      ),
      Expanded(
        child: CursorList(
          path: '/api/conversations/cursor',
          poll: true,
          empty: 'Start a conversation from an item report.',
          tile: (c, refresh) {
            final name = peer(c)['name'] as String;
            final message = c['lastMessage'];
            final unread = c['unreadCount'] ?? 0;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Initials(name),
              title: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${c['item']['name']} · ${c['item']['type']}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    message?['text'] ??
                        (message?['hasImage'] == true
                            ? 'Photo'
                            : 'No messages yet'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: unread > 0
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(shortDate(c['lastActivityAt'])),
                  if (unread > 0)
                    Badge(
                      backgroundColor: yellow,
                      textColor: Colors.black,
                      label: Text('$unread'),
                    ),
                ],
              ),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConversationPage(conversation: c),
                  ),
                );
                if (context.mounted) await refresh();
              },
            );
          },
        ),
      ),
    ],
  );
}

class ConversationPage extends StatefulWidget {
  final Json conversation;
  final String draft;
  const ConversationPage({
    super.key,
    required this.conversation,
    this.draft = '',
  });
  @override
  State<ConversationPage> createState() => _Conversation();
}

class _Conversation extends State<ConversationPage> {
  final list = GlobalKey<CursorListState>();
  late final input = TextEditingController(text: widget.draft);
  late final other = peer(widget.conversation);
  late final id = widget.conversation['item']['id'];
  late final path = "/api/conversations/${widget.conversation['id']}/messages";
  late Json item = widget.conversation['item'];
  bool sending = false;
  String? retryId, lastText;
  ItemPhoto? attachment;
  String activity = '';
  late final events = ChatEvents(
    widget.conversation['id'],
    () {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        list.currentState?.load(poll: true);
      }
    },
    (value) {
      if (mounted) setState(() => activity = value);
    },
  );

  @override
  void initState() {
    super.initState();
    events.start();
    reload();
  }

  @override
  void dispose() {
    events.dispose();
    input.dispose();
    super.dispose();
  }

  Future<void> reload() async {
    try {
      final r = await api.get('/api/items/$id');
      if (mounted) setState(() => item = r['data']);
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    }
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (sending || (text.isEmpty && attachment == null)) return;
    setState(() => sending = true);
    if (text != lastText) retryId = null;
    lastText = text;
    retryId ??= const Uuid().v4();
    final fields = {
      'clientRequestId': retryId,
      if (text.isNotEmpty) 'text': text,
    };
    try {
      if (attachment == null) {
        await api.post(path, data: fields);
      } else {
        await api.post(
          '$path/image',
          data: FormData.fromMap({...fields, 'image': attachment!.part()}),
          options: Options(contentType: Headers.multipartFormDataContentType),
        );
      }
      if (!mounted) return;
      events.typing('');
      input.clear();
      attachment = null;
      retryId = null;
      await list.currentState?.refresh();
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> pick() async {
    try {
      final file = await ItemPhoto.pick();
      if (file != null && mounted) {
        setState(() {
          attachment = file;
          retryId = null;
        });
      }
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    }
  }

  Future<void> handover(String action) async {
    final name = other['name'];
    try {
      if (action == 'Rate') {
        final score = await showDialog<int>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text('Rate $name'),
            children: [
              for (int n = 5; n > 0; n--)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, n),
                  child: Text(
                    '★' * n,
                    style: const TextStyle(
                      fontSize: 24,
                      color: Color(0xffb37a00),
                    ),
                  ),
                ),
            ],
          ),
        );
        if (score == null) return;
        await api.post(
          '/api/ratings',
          data: {'toUserId': other['id'], 'itemId': id, 'score': score},
        );
      } else {
        if (!await confirm(
          context,
          'Was ${item["name"]} handed over with $name?',
          action,
        )) {
          return;
        }
        if (action == 'Confirm return') {
          await api.put(
            '/api/items/$id/return-confirmation',
            data: {'returnedAt': item['returnedAt']},
          );
        } else {
          await api.patch(
            '/api/items/$id/status',
            data: {'status': 'RETURNED', 'returnPartnerId': other['id']},
          );
        }
        await reload();
        await refreshReports(changedId: id);
      }
      if (mounted) {
        notice(
          context,
          action == 'Rate' ? 'Rating submitted.' : 'Handover updated.',
        );
      }
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = other['name'] as String;
    final owner = item['owner']?['id'] == myId;
    final returned = item['status'] == 'RETURNED';
    final locked = widget.conversation['readOnly'] == true;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Initials(name),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    activity.isEmpty ? item['name'] : activity,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await openItem(context, id);
              if (mounted) await reload();
            },
            child: const Text('View item'),
          ),
          PopupMenuButton<String>(
            onSelected: (s) => s == 'Refresh' ? reload() : handover(s),
            itemBuilder: (_) => [
              for (final action in [
                'Refresh',
                if (owner && item['status'] == 'OPEN') 'Mark returned',
                if (returned &&
                    !owner &&
                    item['returnedAt'] != null &&
                    item['returnConfirmedAt'] == null)
                  'Confirm return',
                if (returned) 'Rate',
              ])
                PopupMenuItem(value: action, child: Text(action)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CursorList(
                key: list,
                path: '$path/cursor',
                reverse: true,
                poll: true,
                empty: 'No messages yet.',
                onPage: (page) async {
                  for (final m in page) {
                    if (!context.mounted ||
                        ModalRoute.of(context)?.isCurrent != true) {
                      return;
                    }
                    if (m['senderId'] != myId && m['readAt'] == null) {
                      await api.put("$path/${m['id']}/read");
                    }
                  }
                },
                tile: (m, _) {
                  final mine = m['senderId'] == myId;
                  return Align(
                    alignment: mine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(13),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * .76,
                      ),
                      decoration: BoxDecoration(
                        color: mine ? yellow : colors.surfaceContainer,
                        borderRadius: BorderRadius.circular(18).copyWith(
                          bottomRight: mine ? Radius.zero : null,
                          bottomLeft: mine ? null : Radius.zero,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (m['imageUrl'] != null)
                            AppNetworkImage(
                              imageUrl: m['imageUrl'],
                              width: 225,
                              height: 190,
                              fit: BoxFit.contain,
                            ),
                          if (m['text'] != null)
                            Text(
                              m['text'],
                              style: TextStyle(
                                color: mine ? Colors.black : colors.onSurface,
                              ),
                            ),
                          Text(
                            shortDate(m['createdAt']) +
                                (mine && m['readAt'] != null ? ' ✓✓' : ''),
                            style: TextStyle(
                              fontSize: 11,
                              color: mine
                                  ? Colors.black87
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (returned && !locked)
              const Text('Returned · See the menu for handover actions.'),
            if (locked)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  returned
                      ? 'Returned · See the menu for handover actions.'
                      : 'This conversation is read-only.',
                ),
              )
            else ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Text(
                  'Meet in a public place. Agree on proof of ownership between yourselves.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              if (attachment != null)
                InputChip(
                  avatar: Image.memory(attachment!.bytes, cacheWidth: 64),
                  label: const Text('Photo attached'),
                  onDeleted: sending
                      ? null
                      : () => setState(() {
                          attachment = null;
                          retryId = null;
                        }),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 12, 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: sending ? null : pick,
                      tooltip: 'Attach photo',
                      icon: const Icon(Icons.image_outlined),
                    ),
                    Expanded(
                      child: TextField(
                        enabled: !sending,
                        controller: input,
                        onChanged: events.typing,
                        minLines: 1,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Write a message',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: yellow,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: sending ? null : send,
                      tooltip: 'Send message',
                      icon: const Icon(Icons.send_outlined),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
