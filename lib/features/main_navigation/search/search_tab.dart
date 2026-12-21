import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/localization/locale_keys.dart';
import '../../ai/ai_api.dart';
import '../../ai/listing_detail.dart';
import '../../report_ui.dart' show yellow;

class SearchTab extends StatefulWidget {
  final bool active;
  final int photoRequest;
  final Future<ItemPhoto?> Function() pickPhoto;
  const SearchTab({
    super.key,
    this.active = true,
    this.photoRequest = 0,
    this.pickPhoto = ItemPhoto.pick,
  });
  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _api = AiApi();
  final _query = TextEditingController();
  Timer? _debounce;
  CancelToken? _request;
  ItemPhoto? _photo;
  bool _picking = false;
  List<Listing> _related = [];
  String? _type, _category, _error;
  List<Json> _categories = [];
  List<Listing> _items = [];
  bool _busy = false, _searched = false, _loadingCategories = false;
  String? _categoryError;
  bool _showCategories = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _loadCategories();
  }

  @override
  void didUpdateWidget(SearchTab old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && _categories.isEmpty) _loadCategories();
    if (widget.photoRequest != old.photoRequest) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pickPhoto();
      });
    }
  }

  Future<void> _loadCategories() async {
    if (_loadingCategories) return;
    _loadingCategories = true;
    try {
      final categories = await _api.categories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _categoryError = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _categoryError = aiError(e));
    } finally {
      _loadingCategories = false;
    }
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    _picking = true;
    FocusScope.of(context).unfocus();
    try {
      final photo = await widget.pickPhoto();
      if (!mounted || !widget.active || photo == null) return;
      _query.clear();
      setState(() {
        _photo = photo;
      });
      await _search();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(aiError(e))));
      }
    } finally {
      _picking = false;
    }
  }

  void _changed(String value) {
    _debounce?.cancel();
    _request?.cancel();
    setState(() {
      _photo = null;
      _items = [];
      _related = [];
      _error = null;
      _busy = false;
      _searched = false;
    });
    if (value.trim().isNotEmpty) {
      _debounce = Timer(const Duration(milliseconds: 550), _search);
    }
  }

  Future<void> _search() async {
    _debounce?.cancel();
    _request?.cancel();
    if (_query.text.trim().isEmpty && _photo == null) return;
    final cancel = _request = CancelToken();
    setState(() {
      _busy = true;

      _error = null;
      _searched = true;
      _items = [];
      _related = [];
    });
    try {
      final items = await _api.search(
        query: _query.text.trim(),
        photo: _photo,
        categoryId: _category,
        type: _type,
        cancel: cancel,
      );
      if (!mounted || cancel.isCancelled) return;
      setState(() {
        _items = items;
        _busy = false;
      });
      if (_photo != null && items.length < 5) {
        final categoryId =
            _category ?? (items.firstOrNull?.raw['category']?['id'] as String?);
        if (categoryId != null) {
          try {
            final related = await _api.otherFoundItems(
              categoryId,
              items,
              cancel,
            );
            if (mounted && !cancel.isCancelled) {
              setState(() => _related = related);
            }
          } on Exception {
            // Supplemental listings must never replace a successful search with an error.
          }
        }
      }
    } catch (e) {
      if (mounted && !cancel.isCancelled) setState(() => _error = aiError(e));
    } finally {
      if (mounted && !cancel.isCancelled) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _request?.cancel();
    _query.dispose();
    super.dispose();
  }

  IconData _icon(String name) {
    final key = name.toLowerCase();
    if (key.contains('phone')) return Icons.smartphone;
    if (key.contains('wallet')) return Icons.wallet_outlined;
    if (key.contains('key')) return Icons.key;
    if (key.contains('bag')) return Icons.shopping_bag_outlined;
    if (key.contains('document')) return Icons.description_outlined;
    if (key.contains('pet')) return Icons.pets_outlined;
    if (key.contains('jewel')) return Icons.diamond_outlined;
    return Icons.category_outlined;
  }

  static const _types = {'All': null, 'Lost': 'LOST', 'Found': 'FOUND'};

  Widget _categoryTile(Json category) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = _category == category['id'];
    final foreground = selected ? Colors.black : colors.onSurface;
    final radius = BorderRadius.circular(14);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? yellow : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? yellow : colors.outlineVariant),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            setState(
              () => _category = selected ? null : category['id'] as String,
            );
            _search();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_icon(category['name']), size: 20, color: foreground),
                const SizedBox(height: 5),
                Text(
                  category['name'],
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryGrid() => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 10.0;
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final columns = ((constraints.maxWidth + gap) / (70 * scale + gap))
          .floor()
          .clamp(1, 4);
      return GridView.builder(
        shrinkWrap: true,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: gap,
          mainAxisSpacing: gap,
          mainAxisExtent: 42 + 34 * scale,
        ),
        itemCount: _categories.length,
        itemBuilder: (_, index) => _categoryTile(_categories[index]),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final photo = _photo;
    final categoryName =
        _categories.firstWhereOrNull((c) => c['id'] == _category)?['name']
            as String?;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _query,
                  maxLength: 2000,
                  textInputAction: TextInputAction.search,
                  onChanged: _changed,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: LocaleKeys.searchHint.tr,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Search by photo',
                      icon: const Icon(Icons.image_search_outlined),
                      onPressed: _pickPhoto,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Category filters',
                isSelected: _showCategories,
                onPressed: () =>
                    setState(() => _showCategories = !_showCategories),
                icon: const Icon(Icons.filter_list),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (photo != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      photo.bytes,
                      width: 64,
                      height: 64,
                      cacheWidth: 180,
                      fit: BoxFit.cover,
                      semanticLabel: 'Search photo',
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Photo search', style: theme.textTheme.titleSmall),
                        Text(
                          'Open found reports only',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove search photo',
                    onPressed: () => _changed(''),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              if (photo == null)
                for (final entry in _types.entries)
                  ChoiceChip(
                    label: Text(entry.key),
                    selected: _type == entry.value,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _type = entry.value);
                      _search();
                    },
                  ),
              if (categoryName != null && !_showCategories)
                InputChip(
                  label: Text(categoryName),
                  deleteButtonTooltipMessage: 'Clear category',
                  onDeleted: () {
                    setState(() => _category = null);
                    _search();
                  },
                ),
            ],
          ),
          if (_showCategories) ...[
            const SizedBox(height: 16),
            Text('BROWSE CATEGORIES', style: theme.textTheme.titleSmall),
            if (_loadingCategories) const LinearProgressIndicator(),
            if (_categoryError != null)
              TextButton(
                onPressed: _loadCategories,
                child: const Text('Retry categories'),
              ),
            const SizedBox(height: 8),
            if (_categories.isNotEmpty) _categoryGrid(),
          ],
          const SizedBox(height: 20),
          if (_busy)
            const LinearProgressIndicator()
          else if (_error != null) ...[
            Text(_error!),
            TextButton(onPressed: _search, child: const Text('Retry search')),
          ] else if (!_searched)
            Text(
              'Describe an item or choose a photo.',
              style: theme.textTheme.bodyMedium,
            )
          else ...[
            Text(
              photo == null
                  ? 'RESULTS (${_items.length})'
                  : 'PHOTO RESULTS (${_items.length})',
              style: theme.textTheme.titleSmall,
            ),
            if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  photo == null
                      ? 'No matching reports.'
                      : _category != null
                      ? 'No indexed photos match this category. Try clearing the category.'
                      : 'No indexed photos found. Try a text search.',
                ),
              ),
            for (final item in _items) _resultCard(item, colors, theme),
            if (_related.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(
                'OTHER FOUND ITEMS IN THIS CATEGORY',
                style: theme.textTheme.titleSmall,
              ),
              Text(
                'Listed by category only. These photos were not ranked.',
                style: theme.textTheme.bodySmall,
              ),
              for (final item in _related) _resultCard(item, colors, theme),
            ],
          ],
        ],
      ),
    );
  }

  Widget _resultCard(Listing item, ColorScheme colors, ThemeData theme) => Card(
    margin: const EdgeInsets.only(top: 8),
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: colors.outlineVariant),
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListTile(
      onTap: () => showListing(context, item),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: 52,
          child: item.photos.isEmpty
              ? ColoredBox(
                  color: colors.surfaceContainerHighest,
                  child: const Icon(Icons.inventory_2_outlined),
                )
              : CachedNetworkImage(
                  imageUrl: item.photos.first,
                  memCacheWidth: 156,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const Icon(Icons.image_outlined),
                ),
        ),
      ),
      title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          if (item.category.isNotEmpty) item.category,
          if (item.photoScore != null)
            'Similarity ${item.photoScore!.toStringAsFixed(2)}',
        ].join(' · '),
      ),
      trailing: Text(item.type, style: theme.textTheme.labelSmall),
    ),
  );
}
