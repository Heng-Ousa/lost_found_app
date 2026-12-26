import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item/views/item_detail_page.dart';
import '../../../core/localization/locale_keys.dart';
import '../../ai/matches_screen.dart';
import 'home_controls.dart';
import 'home_data.dart';
import 'home_report_card.dart';
import '../../map/widgets/report_map.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, this.onOpenSearch, this.onPhotoSearch});

  final VoidCallback? onOpenSearch, onPhotoSearch;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final HomeController controller = Get.find<HomeController>();
  final ScrollController _scrollController = ScrollController();
  HomeView _view = HomeView.list;
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final remaining = _scrollController.position.extentAfter;

    if (remaining < 200 && controller.loadMoreError.value == null) {
      controller.loadMore();
    }
  }

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMap = _view == HomeView.map;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeLocationHeader(
              compact: isMap,
              onAreaTap: isMap
                  ? null
                  : () => setState(() => _view = HomeView.map),
            ),
            const SizedBox(height: 16),
            HomeSearchField(
              onTap: widget.onOpenSearch,
              onPhotoSearch: widget.onPhotoSearch,
            ),
            const SizedBox(height: 12),
            if (!isMap) ...[
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MatchesScreen(),
                  ),
                ),
                icon: const Icon(Icons.join_inner_rounded),
                label: Text(LocaleKeys.possibleMatches.tr),
              ),
              const SizedBox(height: 12),
              Obx(() {
                if (controller.isLoadingCategories.value) {
                  return const LinearProgressIndicator();
                }
                if (controller.categoryError.value != null) {
                  return TextButton(
                    onPressed: controller.fetchCategories,
                    child: const Text('Retry loading categories'),
                  );
                }
                return HomeCategoryFilters(
                  categories: controller.categories.toList(),
                  selectedCategoryId: controller.selectedCategoryId.value,
                  enabled:
                      !controller.isLoading.value &&
                      !controller.isLoadingMore.value,
                  onCategorySelected: (categoryId) {
                    if (categoryId == controller.selectedCategoryId.value) {
                      return;
                    }
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                    controller.selectCategory(categoryId);
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
            HomeViewHeader(
              title: isMap
                  ? LocaleKeys.homeNearYou.tr
                  : LocaleKeys.homeRecentReports.tr,
              selectedView: _view,
              onViewSelected: (view) {
                if (view != _view) setState(() => _view = view);
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: isMap
                  ? const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ReportMap(),
                    )
                  : RefreshIndicator(
                      onRefresh: controller.fetchItems,
                      child: _buildItemList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemList() {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value != null && controller.items.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(controller.errorMessage.value!),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: controller.fetchItems,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      if (controller.items.isEmpty) {
        return const Center(child: Text('No reports available'));
      }

      final itemCount = controller.items.length;
      final loadingMore = controller.isLoadingMore.value;
      final paginationError = controller.loadMoreError.value;

      final showFooter = loadingMore || paginationError != null;

      return ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: itemCount + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == itemCount) {
            if (paginationError != null) {
              return Center(
                child: TextButton(
                  onPressed: controller.loadMore,
                  child: const Text('Retry loading more'),
                ),
              );
            }

            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final item = controller.items[index];

          return Padding(
            key: ValueKey(item.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Get.to(() => ItemDetailPage(item: item));
              },
              child: HomeReportCard(report: item),
            ),
          );
        },
      );
    });
  }
}
