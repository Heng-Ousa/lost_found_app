import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';
import 'home_data.dart';

class HomeLocationHeader extends StatelessWidget {
  const HomeLocationHeader({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!compact) ...[
                Text(
                  LocaleKeys.homeYourArea.tr,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 3),
              ],
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: colorScheme.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    LocaleKeys.homeArea.tr,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!compact)
          Semantics(
            label: LocaleKeys.notifications.tr,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: colorScheme.onSurface,
                    size: 21,
                  ),
                  Positioned(
                    top: 8,
                    right: 9,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key, this.onTap, this.onPhotoSearch});

  final VoidCallback? onTap, onPhotoSearch;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: TextField(
        readOnly: true,
        onTap: onTap,
        decoration: InputDecoration(
          hintText: LocaleKeys.homeSearchHint.tr,
          suffixIcon: IconButton(
            tooltip: 'Search by photo',
            onPressed: onPhotoSearch,
            icon: const Icon(Icons.image_search_outlined),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class HomeCategoryFilters extends StatelessWidget {
  const HomeCategoryFilters({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final HomeCategory selectedCategory;
  final ValueChanged<HomeCategory> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _HomeCategoryChip(
            label: LocaleKeys.homeCategoryAll.tr,
            category: HomeCategory.all,
            selectedCategory: selectedCategory,
            onSelected: onCategorySelected,
          ),
          const SizedBox(width: 8),
          _HomeCategoryChip(
            label: LocaleKeys.homeCategoryPhones.tr,
            category: HomeCategory.phones,
            selectedCategory: selectedCategory,
            onSelected: onCategorySelected,
          ),
          const SizedBox(width: 8),
          _HomeCategoryChip(
            label: LocaleKeys.homeCategoryWallets.tr,
            category: HomeCategory.wallets,
            selectedCategory: selectedCategory,
            onSelected: onCategorySelected,
          ),
          const SizedBox(width: 8),
          _HomeCategoryChip(
            label: LocaleKeys.homeCategoryKeys.tr,
            category: HomeCategory.keys,
            selectedCategory: selectedCategory,
            onSelected: onCategorySelected,
          ),
        ],
      ),
    );
  }
}

class _HomeCategoryChip extends StatelessWidget {
  const _HomeCategoryChip({
    required this.label,
    required this.category,
    required this.selectedCategory,
    required this.onSelected,
  });

  final String label;
  final HomeCategory category;
  final HomeCategory selectedCategory;
  final ValueChanged<HomeCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = selectedCategory == category;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(category),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      selectedColor: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.surface,
      side: BorderSide(
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant,
      ),
      shape: const StadiumBorder(),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6),
    );
  }
}

class HomeViewHeader extends StatelessWidget {
  const HomeViewHeader({
    super.key,
    required this.title,
    required this.selectedView,
    required this.onViewSelected,
  });

  final String title;
  final HomeView selectedView;
  final ValueChanged<HomeView> onViewSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ),
        _HomeViewSelector(
          label: LocaleKeys.homeViewList.tr,
          view: HomeView.list,
          selectedView: selectedView,
          onSelected: onViewSelected,
        ),
        _HomeViewSelector(
          label: LocaleKeys.homeViewMap.tr,
          view: HomeView.map,
          selectedView: selectedView,
          onSelected: onViewSelected,
        ),
      ],
    );
  }
}

class _HomeViewSelector extends StatelessWidget {
  const _HomeViewSelector({
    required this.label,
    required this.view,
    required this.selectedView,
    required this.onSelected,
  });

  final String label;
  final HomeView view;
  final HomeView selectedView;
  final ValueChanged<HomeView> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = selectedView == view;

    return InkWell(
      onTap: () => onSelected(view),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: selected
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
