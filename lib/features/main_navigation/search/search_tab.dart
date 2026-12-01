import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';

class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _searchController = TextEditingController();
  var _hasQuery = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) =>
              setState(() => _hasQuery = value.trim().isNotEmpty),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: LocaleKeys.searchHint.tr,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _hasQuery
                ? IconButton(
                    tooltip: LocaleKeys.clearSearch.tr,
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _hasQuery = false);
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 64),
        Icon(
          _hasQuery ? Icons.manage_search : Icons.search,
          size: 48,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          (_hasQuery
                  ? LocaleKeys.searchUnavailableTitle
                  : LocaleKeys.searchPromptTitle)
              .tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          (_hasQuery
                  ? LocaleKeys.searchUnavailableBody
                  : LocaleKeys.searchPromptBody)
              .tr,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
