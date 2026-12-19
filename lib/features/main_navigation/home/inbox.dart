import 'package:flutter/material.dart';
import '../../ai/ai_api.dart';
import '../../report_ui.dart';

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});
  @override
  State<NotificationBell> createState() => _Bell();
}

class _Bell extends State<NotificationBell> {
  int unread = 0;
  @override
  void initState() {
    super.initState();
    count();
  }

  Future<void> count() async {
    try {
      final result = await api.get('/api/notifications/unread-count');
      if (mounted) setState(() => unread = result['data'] as int);
    } catch (_) {
      /* The inbox remains accessible when the badge cannot load. */
    }
  }

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: 'Notifications',
    icon: Badge.count(
      count: unread,
      isLabelVisible: unread > 0,
      child: const Icon(Icons.notifications_none_rounded),
    ),
    onPressed: () async {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Inbox()),
      );
      if (mounted) await count();
    },
  );
}

class Inbox extends StatefulWidget {
  const Inbox({super.key});
  @override
  State<Inbox> createState() => _Inbox();
}

class _Inbox extends State<Inbox> {
  final list = GlobalKey<CursorListState>();
  Future<void> mark(String path) async {
    try {
      await api.patch('/api/notifications/$path');
      await list.currentState?.refresh();
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Notifications'),
      actions: [
        TextButton(
          onPressed: () => mark('read-all'),
          child: const Text('Read all'),
        ),
      ],
    ),
    body: CursorList(
      key: list,
      path: '/api/notifications/cursor',
      empty: 'No notifications yet.',
      tile: (n, _) {
        final read = n['isRead'] == true;
        return ListTile(
          leading: Icon(
            read ? Icons.drafts_outlined : Icons.mark_email_unread_outlined,
          ),
          title: Text(
            n['message'],
            style: TextStyle(
              fontWeight: read ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Text(shortDate(n['createdAt'])),
          onTap: read ? null : () => mark("${n['id']}/read"),
        );
      },
    ),
  );
}
