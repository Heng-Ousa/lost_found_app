import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/localization/language_controller.dart';
import '../../core/localization/locale_config.dart';
import '../../core/localization/locale_keys.dart';
import '../../core/theme/theme_controller.dart';
import '../auth/presentation/controllers/auth_controller.dart';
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
      appBar: _selectedIndex == 0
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
          HomeTab(onOpenSearch: () => setState(() => _selectedIndex = 1)),
          const SearchTab(),
          const ChatTab(),
          ProfileTab(
            user: user,
            onOpenSettings: () => Get.to<void>(
              () => const SettingsScreen(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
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
