import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/core/widgets/app_dialog.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item/views/item_detail_page.dart';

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
  final HomeController controller = Get.find<HomeController>();
  final ScrollController _scrollController = ScrollController();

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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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

            HomeViewHeader(
              title: LocaleKeys.homeRecentReports.tr,
              selectedView: HomeView.list,
              onViewSelected: (view) {
                if (view == HomeView.map) {
                  AppDialog.showError(
                    'Map is not implemented yet.',
                    title: 'Location',
                  );
                }
              },
            ),

            const SizedBox(height: 10),

            Expanded(
              child: RefreshIndicator(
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
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Get.to(() => ItemDetailPage(item: item));
              },
              child: HomeReportCard(report: item),
            )
          );
        },
      );
    });
  }
}
