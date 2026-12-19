import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/item/controllers/home_controller.dart';
import 'package:l_f_app/features/item_report/bindings/item_report_binding.dart';
import 'package:l_f_app/features/item_report/views/item_report_page.dart';

import '../../core/localization/language_controller.dart';
import '../../core/localization/locale_config.dart';
import '../../core/localization/locale_keys.dart';
import '../../core/theme/theme_controller.dart';
import '../auth/presentation/controllers/auth_controller.dart';
import '../ai/assistant_sheet.dart';
import '../ai/report_screen.dart';
import 'chat/chat_tab.dart';
import 'custom_bottom_navigation_bar.dart';
import 'home/home_tab.dart';
import 'profile/profile_tab.dart';
import 'search/search_tab.dart';
import 'settings/settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  var _selectedIndex = 0;
  var _photoRequest = 0;

  static const _tabTitles = [
    LocaleKeys.home,
    LocaleKeys.search,
    LocaleKeys.chat,
    LocaleKeys.profile,
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();
    final authController = Get.find<AuthController>();
    final user = authController.user.value;

    return Scaffold(
      appBar: _selectedIndex <= 1
          ? null
          : AppBar(
              title: Text(_tabTitles[_selectedIndex].tr),
              actions: [
                Obx(
                  () => PopupMenuButton<ThemeMode>(
                    tooltip: LocaleKeys.theme.tr,
                    icon: Icon(_themeIcon(themeController.themeMode.value)),
                    onSelected: themeController.setThemeMode,
                    itemBuilder: (context) => [
                      _themeMenuItem(ThemeMode.system, LocaleKeys.system),
                      _themeMenuItem(ThemeMode.light, LocaleKeys.light),
                      _themeMenuItem(ThemeMode.dark, LocaleKeys.dark),
                    ],
                  ),
                ),
                Obx(() {
                  final currentLocale = languageController.locale.value;
                  return PopupMenuButton<Locale>(
                    tooltip: LocaleKeys.language.tr,
                    icon: const Icon(Icons.language),
                    onSelected: languageController.setLocale,
                    itemBuilder: (context) =>
                        LocaleConfig.supportedLocales.map((locale) {
                          final label = locale.languageCode == 'en'
                              ? LocaleKeys.english.tr
                              : LocaleKeys.khmer.tr;
                          return PopupMenuItem(
                            value: locale,
                            child: Row(
                              children: [
                                Text(label),
                                if (currentLocale == locale) ...[
                                  const Spacer(),
                                  const Icon(Icons.check),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                  );
                }),
                IconButton(
                  tooltip: LocaleKeys.logout.tr,
                  onPressed: authController.logout,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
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
          const ChatTab(),
          ProfileTab(
            user: user,
            onOpenSettings: () => Get.to<void>(() => const SettingsScreen()),
          ),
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

            await homeController.fetchItems();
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

  PopupMenuItem<ThemeMode> _themeMenuItem(ThemeMode mode, String labelKey) {
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          Icon(_themeIcon(mode)),
          const SizedBox(width: 12),
          Text(labelKey.tr),
        ],
      ),
    );
  }

  IconData _themeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };
}
