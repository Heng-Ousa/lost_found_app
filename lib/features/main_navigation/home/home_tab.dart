import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';
import '../../ai/matches_screen.dart';
import 'home_controls.dart';
import 'home_data.dart';
import 'home_map_preview.dart';
import 'home_report_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, this.onOpenSearch, this.onPhotoSearch});

  final VoidCallback? onOpenSearch, onPhotoSearch;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  var _selectedCategory = HomeCategory.all;
  var _selectedView = HomeView.list;

  @override
  Widget build(BuildContext context) {
    final visibleReports = _selectedCategory == HomeCategory.all
        ? homeReports
        : homeReports
              .where((report) => report.category == _selectedCategory)
              .toList();

    if (_selectedView == HomeView.map) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HomeLocationHeader(compact: true),
              const SizedBox(height: 16),
              HomeSearchField(
                onTap: widget.onOpenSearch,
                onPhotoSearch: widget.onPhotoSearch,
              ),
              const SizedBox(height: 16),
              HomeViewHeader(
                title: LocaleKeys.homeNearYou.tr,
                selectedView: _selectedView,
                onViewSelected: _selectView,
              ),
              const SizedBox(height: 10),
              Expanded(child: HomeMapPreview(reports: visibleReports)),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          const HomeLocationHeader(),
          const SizedBox(height: 16),
          HomeSearchField(
            onTap: widget.onOpenSearch,
            onPhotoSearch: widget.onPhotoSearch,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MatchesScreen()),
            ),
            icon: const Icon(Icons.join_inner_rounded),
            label: Text(LocaleKeys.possibleMatches.tr),
          ),
          const SizedBox(height: 8),
          HomeCategoryFilters(
            selectedCategory: _selectedCategory,
            onCategorySelected: _selectCategory,
          ),
          const SizedBox(height: 16),
          HomeViewHeader(
            title: LocaleKeys.homeRecentReports.tr,
            selectedView: _selectedView,
            onViewSelected: _selectView,
          ),
          const SizedBox(height: 10),
          ...visibleReports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: HomeReportCard(report: report),
            ),
          ),
        ],
      ),
    );
  }

  void _selectCategory(HomeCategory category) {
    setState(() => _selectedCategory = category);
  }

  void _selectView(HomeView view) {
    setState(() => _selectedView = view);
  }
}
