import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/localization/locale_keys.dart';
import '../../auth/domain/entities/user_entity.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../saved_item/views/saved_items_page.dart';
import '../../ai/ai_api.dart';
import '../../report_ui.dart';
import '../../item/models/item_model.dart';
import '../../item/views/item_detail_page.dart';
import '../../ai/matches_screen.dart';
import '../../help_feedback/bindings/help_feedback_binding.dart';
import '../../help_feedback/views/help_feedback_page.dart';

class ProfileTab extends StatefulWidget {
  final UserEntity? user;
  final VoidCallback onOpenSettings;
  const ProfileTab({
    super.key,
    required this.user,
    required this.onOpenSettings,
  });
  @override
  State<ProfileTab> createState() => _Profile();
}

class _Profile extends State<ProfileTab> {
  Json? profile;
  List<ItemModel>? reports;
  String? error;
  int revision = 0;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final token = ++revision;
    setState(() => error = null);
    try {
      final data = await api.get('/api/users/me');
      if (!mounted || revision != token) return;
      setState(() => profile = data['data']);
      final all = await ownReports().toList();
      if (!mounted || revision != token) return;
      setState(() => reports = all);
    } catch (e) {
      if (mounted && revision == token) setState(() => error = aiError(e));
    }
  }

  Future<void> edit() async {
    String name = profile!['name'], phone = profile!['phone'] ?? '';
    final key = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit profile'),
        content: Form(
          key: key,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  maxLength: 255,
                  decoration: const InputDecoration(labelText: 'Name'),
                  onChanged: (v) => name = v.trim(),
                  validator: (v) => v!.trim().isEmpty ? 'Enter a name' : null,
                ),
                TextFormField(
                  initialValue: phone,
                  maxLength: 50,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  onChanged: (v) => phone = v.trim(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final res = await api.put(
        '/api/users/me',
        data: {'name': name, 'phone': phone},
      );
      final p = res['data'];
      if (myId != p['id']) return;
      await Get.find<AuthController>().saveProfile(
        UserEntity(
          id: p['id'],
          email: p['email'],
          name: p['name'],
          avatar: p['profilePhotoUrl'],
        ),
      );
      if (mounted) setState(() => profile = p);
    } catch (e) {
      if (mounted) notice(context, aiError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = profile?['name'] ?? widget.user?.name ?? '';
    Widget stat(String label, Object? value) => Expanded(
      child: Column(
        children: [
          Text(value?.toString() ?? '—', style: heading),
          Text(label),
        ],
      ),
    );
    Widget row(IconData icon, String title, VoidCallback? action) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: action,
    );
    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Initials(name),
            title: Text(name, style: heading),
            subtitle: Text(widget.user?.email ?? ''),
            trailing: IconButton.outlined(
              onPressed: profile == null ? null : edit,
              tooltip: 'Edit profile',
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
          if (error != null)
            TextButton(onPressed: load, child: Text('$error Retry')),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  stat('Reports', reports?.length),
                  stat(
                    'Returned',
                    reports?.where((i) => i.status == 'RETURNED').length,
                  ),
                  stat('Rating', profile?['ratingAvg']),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card.outlined(
            child: Column(
              children: [
                row(
                  Icons.assignment_outlined,
                  'My reports',
                  reports == null
                      ? null
                      : () async {
                          await Get.to(
                            () => MyReports(reports!, load, () => reports!),
                          );
                          if (mounted) await load();
                        },
                ),
                row(
                  Icons.bookmark_outline,
                  'Saved items',
                  () => Get.to(() => const SavedItemsPage()),
                ),
                row(
                  Icons.join_inner,
                  LocaleKeys.possibleMatches.tr,
                  () => Get.to(() => const MatchesScreen()),
                ),
                row(
                  Icons.star_border,
                  'My ratings',
                  () => Get.to(
                    () => Scaffold(
                      appBar: AppBar(title: const Text('My ratings')),
                      body: CursorList(
                        path: '/api/ratings/user/$myId/cursor',
                        empty: 'No ratings yet.',
                        tile: (r, _) => ListTile(
                          title: Text(r['fromUser']?['name'] ?? 'Member'),
                          subtitle: Text(
                            r['comment'] ?? shortDate(r['createdAt']),
                          ),
                          trailing: Text("★ ${r['score']}"),
                        ),
                      ),
                    ),
                  ),
                ),
                row(
                  Icons.settings_outlined,
                  LocaleKeys.settings.tr,
                  widget.onOpenSettings,
                ),
                row(
                  Icons.help_outline,
                  'Help & feedback',
                  () => Get.to(
                    () => const HelpFeedbackPage(),
                    binding: HelpFeedbackBinding(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: Get.find<AuthController>().logout,
            child: Text(LocaleKeys.logout.tr),
          ),
        ],
      ),
    );
  }
}

class MyReports extends StatefulWidget {
  final List<ItemModel> initial;
  final Future<void> Function() refresh;
  final List<ItemModel> Function() current;
  const MyReports(this.initial, this.refresh, this.current, {super.key});
  @override
  State<MyReports> createState() => _Reports();
}

class _Reports extends State<MyReports> {
  late List<ItemModel> reports = widget.initial;
  Future<void> reload() async {
    await widget.refresh();
    if (mounted) setState(() => reports = widget.current());
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('MY REPORTS', style: heading),
        bottom: const TabBar(
          indicatorColor: yellow,
          tabs: [
            Tab(text: 'Active'),
            Tab(text: 'Closed'),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          for (final active in [true, false]) list(active),
        ],
      ),
    ),
  );
  Widget list(bool active) {
    final items = reports.where((i) => (i.status == 'OPEN') == active).toList();
    return RefreshIndicator(
      onRefresh: reload,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        itemCount: items.isEmpty ? 1 : items.length,
        itemBuilder: (ctx, i) {
          if (items.isEmpty) {
            return const Center(child: Text('No reports in this section.'));
          }
          final item = items[i];
          return Card.outlined(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              leading: AppNetworkImage(
                imageUrl: item.thumbnail,
                width: 50,
                height: 50,
              ),
              title: Text(item.name),
              subtitle: Text(
                '${item.type} · ${item.status} · ${shortDate(item.createdAt)}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ItemDetailPage(item: item)),
                );
                if (mounted) await reload();
              },
            ),
          );
        },
      ),
    );
  }
}
