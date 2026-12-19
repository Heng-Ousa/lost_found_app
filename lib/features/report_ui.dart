import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/network/api_client.dart';
import 'auth/presentation/controllers/auth_controller.dart';
import 'ai/ai_api.dart';

const yellow = Color(0xffffc400);
const heading = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w900,
  letterSpacing: .3,
);
final primaryAction = FilledButton.styleFrom(
  backgroundColor: yellow,
  foregroundColor: Colors.black,
  minimumSize: const Size(0, 52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
);
ApiClient get api => Get.find<ApiClient>();
String? get myId => Get.find<AuthController>().user.value?.id;
String shortDate(dynamic raw) {
  final d = DateTime.tryParse(raw.toString())?.toLocal();
  if (d == null) return '';
  final now = DateTime.now();
  if (DateUtils.isSameDay(d, now)) {
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
  return '${d.day}/${d.month}/${d.year}';
}

void notice(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(BuildContext context, String title, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class Initials extends StatelessWidget {
  final String name;
  const Initials(this.name, {super.key});
  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: yellow,
    foregroundColor: Colors.black,
    radius: 24,
    child: Text(
      name
          .trim()
          .split(RegExp(r'\s+'))
          .where((s) => s.isNotEmpty)
          .take(2)
          .map((s) => s.characters.first)
          .join()
          .toUpperCase(),
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
  );
}

class MapPreview extends StatelessWidget {
  final bool detail;
  const MapPreview({super.key, this.detail = false});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: () => notice(context, 'Map is not implemented yet.'),
        child: Column(
          children: [
            SizedBox(
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    spacing: 8,
                    children: [
                      for (int i = 0; i < 2; i++)
                        Expanded(
                          child: Row(
                            spacing: 10,
                            children: [
                              for (final width in [4, 3, 2, 3])
                                Expanded(
                                  flex: width,
                                  child: ColoredBox(
                                    color: colors.surfaceContainerHigh,
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const Icon(Icons.location_on, size: 36, color: Colors.black),
                  const Positioned(
                    top: 24,
                    child: Icon(Icons.circle, color: yellow, size: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(child: Text('Location')),
                  Text(
                    detail ? 'Open map' : 'Pick on map',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: yellow,
                      decorationThickness: 3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CursorList extends StatefulWidget {
  final String path, empty;
  final Widget Function(Json row, Future<void> Function() refresh) tile;
  final bool reverse, poll;
  final Future<void> Function(List<Json>)? onPage;
  const CursorList({
    super.key,
    required this.path,
    required this.tile,
    required this.empty,
    this.reverse = false,
    this.poll = false,
    this.onPage,
  });
  @override
  State<CursorList> createState() => CursorListState();
}

class CursorListState extends State<CursorList> {
  List<Json> rows = [];
  String? cursor, error;
  bool loading = false;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    refresh();
    if (widget.poll) {
      timer = Timer.periodic(const Duration(seconds: 8), (_) {
        if (mounted &&
            !loading &&
            ModalRoute.of(context)?.isCurrent == true &&
            WidgetsBinding.instance.lifecycleState ==
                AppLifecycleState.resumed) {
          load(poll: true);
        }
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  int generation = 0;
  Future<void> refresh() => load();
  Future<void> load({bool next = false, bool poll = false}) async {
    if (next && (loading || cursor == null)) return;
    final token = ++generation;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await api.get(
        widget.path,
        query: {if (next) 'cursor': cursor, 'size': 30},
      );
      if (!mounted || generation != token) return;
      final data = response['data'] as Json;
      final page = List<Json>.from(data['content']);
      final overlap =
          poll && page.any((a) => rows.any((b) => a['id'] == b['id']));
      final merged = <String, Json>{
        for (final row in [if (next) ...rows, ...page]) row['id']: row,
      };
      if (overlap) {
        for (final row in rows) {
          merged.putIfAbsent(row['id'], () => row);
        }
      }
      rows = merged.values.toList();
      if (!overlap) {
        cursor = data['hasNext'] == true ? data['nextCursor'] : null;
      }
      await widget.onPage?.call(page);
    } catch (e) {
      if (mounted && generation == token) error = aiError(e);
    } finally {
      if (mounted && generation == token) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: refresh,
    child: ListView.builder(
      reverse: widget.reverse,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      itemCount: rows.length + 1,
      itemBuilder: (context, i) {
        if (i < rows.length) return widget.tile(rows[i], refresh);
        if (error != null) {
          return TextButton(
            onPressed: () => load(next: cursor != null),
            child: Text('$error  Retry'),
          );
        }
        if (loading && rows.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (rows.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(32),
            child: Text(widget.empty, textAlign: TextAlign.center),
          );
        }
        if (cursor != null) {
          return TextButton(
            onPressed: loading ? null : () => load(next: true),
            child: Text(widget.reverse ? 'Older messages' : 'Load more'),
          );
        }
        return const SizedBox.shrink();
      },
    ),
  );
}
