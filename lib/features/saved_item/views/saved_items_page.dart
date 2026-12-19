import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/item/views/item_detail_page.dart';
import 'package:l_f_app/features/main_navigation/home/home_report_card.dart';
import 'package:l_f_app/features/saved_item/controllers/saved_item_controller.dart';

class SavedItemsPage extends GetView<SavedItemController>{

  const SavedItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
              () => Text(
            'Saved Items (${controller.savedItems.length})',
          ),
        ),
      ),
      body: SafeArea(
          child: Obx(() {
            if(controller.isLoading.value && controller.savedItems.isEmpty){
              return const Center(
                  child: CircularProgressIndicator()
              );
            }
            if(controller.errorMessage.value != null &&
            controller.savedItems.isEmpty
            ){
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.errorMessage.value!),

                  const SizedBox(height: 12),

                  FilledButton(
                    onPressed: controller.loadSavedIds,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
            }
            return RefreshIndicator(
              onRefresh: controller.loadSavedIds,
              child: controller.savedItems.isEmpty
                  ? _buildEmptyState()
                  : _buildSavedItems(),
            );
          }
          )
      ),
    );
  }


  Widget _buildEmptyState(){
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 120),

        Icon(
          Icons.bookmark_border_rounded,
          size: 64,
          color: Colors.grey,
        ),

        SizedBox(height: 16),

        Text(
          'No saved items yet',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 8),

        Text(
          'Bookmark reports to find them here.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }


  Widget _buildSavedItems(){
    final records = controller.savedItems.toList();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = records[index].item;

        return InkWell(
          key: ValueKey(item.id),
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Get.to(() => ItemDetailPage(item: item));
          },
          child: HomeReportCard(report: item),
        );
      },
    );
  }
}