import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/localization/locale_keys.dart';
import 'ai_api.dart';
import 'listing_detail.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final _api = AiApi();
  late Future<List<ItemMatch>> _matches = _api.matches();
  String? _opening;

  void _reload() => setState(() => _matches = _api.matches());

  Future<void> _open(ItemMatch match) async {
    if (_opening != null) return;
    setState(() => _opening = match.foundId);
    try {
      final item = await _api.listing(match.foundId);
      if (mounted) showListing(context, item);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(aiError(error))));
      }
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.possibleMatches.tr),
        actions: [
          IconButton(
            tooltip: labels.refreshIndicatorSemanticLabel,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<ItemMatch>>(
          future: _matches,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final matches = snapshot.data ?? [];
            if (matches.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        snapshot.hasError
                            ? LocaleKeys.matchesError.tr
                            : LocaleKeys.matchesEmpty.tr,
                        textAlign: TextAlign.center,
                      ),
                      if (snapshot.hasError)
                        TextButton(
                          onPressed: _reload,
                          child: Text(LocaleKeys.retry.tr),
                        ),
                    ],
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(LocaleKeys.matchesHint.tr),
                const SizedBox(height: 12),
                for (final match in matches)
                  Card(
                    child: ListTile(
                      title: Text(match.foundName),
                      subtitle: Text(
                        [
                          LocaleKeys.matchedReport.trParams({
                            'name': match.lostName,
                          }),
                          if (match.foundAt != null)
                            labels.formatMediumDate(match.foundAt!),
                        ].join('\n'),
                      ),
                      trailing: _opening == match.foundId
                          ? const CircularProgressIndicator.adaptive()
                          : const Icon(Icons.chevron_right),
                      onTap: () => _open(match),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
