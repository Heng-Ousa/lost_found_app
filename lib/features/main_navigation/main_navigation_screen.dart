import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item_report/bindings/item_report_binding.dart';
import 'package:l_f_app/features/item_report/views/item_report_page.dart';

import '../../core/localization/locale_keys.dart';
import '../auth/presentation/controllers/auth_controller.dart';
import '../ai/assistant_sheet.dart';

import 'chat/chat_tab.dart';
import 'custom_bottom_navigation_bar.dart';
import 'home/home_tab.dart';
import 'profile/profile_tab.dart';
import 'search/search_tab.dart';
import 'settings/settings_screen.dart';
import 'package:l_f_app/features/map/controllers/item_map_controller.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  var _selectedIndex = 0;
  var _photoRequest = 0;

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: _selectedIndex == 2
          ? AppBar(title: Text(LocaleKeys.chat.tr.toUpperCase()))
          : null,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeTab(
            onOpenSearch: () => setState(() => _selectedIndex = 1),
            onPhotoSearch: () => setState(() {
              _selectedIndex = 1;
              _photoRequest++;
            }),
          ),
          SearchTab(active: _selectedIndex == 1, photoRequest: _photoRequest),
          if (_selectedIndex == 2) const ChatTab() else const SizedBox.shrink(),
          if (_selectedIndex == 3)
            SafeArea(
              child: Obx(
                () => ProfileTab(
                  user: authController.user.value,
                  onOpenSettings: () =>
                      Get.to<void>(() => const SettingsScreen()),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Ask Lost & Found',
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          showDragHandle: true,
          builder: (_) => const AssistantSheet(),
        ),
        child: const Icon(Icons.auto_awesome_outlined),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        onActionPressed: () async {
          final created = await Get.to<bool>(
            () => const ItemReportPage(),
            binding: ItemReportBinding(),
          );
          if (created == true && context.mounted) {
            final homeController = Get.find<HomeController>();

            if (_selectedIndex == 3) {
              setState(() => _selectedIndex = 0);
            }
            await homeController.fetchItems();
            if (Get.isRegistered<ItemMapController>()) {
              await Get.find<ItemMapController>().load();
            }
            if (!context.mounted) return;

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Report submitted.')));
          }
        },
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
