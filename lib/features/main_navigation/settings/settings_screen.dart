import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/language_controller.dart';
import '../../../core/localization/locale_config.dart';
import '../../../core/localization/locale_keys.dart';
import '../../../core/theme/theme_controller.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import 'account_security_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();
    final authController = Get.find<AuthController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.settings.tr)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionHeading(title: LocaleKeys.preferences.tr),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Obx(
                  () => ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(LocaleKeys.theme.tr),
                    subtitle: Wrap(
                      spacing: 8,
                      children: [
                        _ThemeChoice(
                          label: LocaleKeys.system.tr,
                          mode: ThemeMode.system,
                          selectedMode: themeController.themeMode.value,
                          onSelected: themeController.setThemeMode,
                        ),
                        _ThemeChoice(
                          label: LocaleKeys.light.tr,
                          mode: ThemeMode.light,
                          selectedMode: themeController.themeMode.value,
                          onSelected: themeController.setThemeMode,
                        ),
                        _ThemeChoice(
                          label: LocaleKeys.dark.tr,
                          mode: ThemeMode.dark,
                          selectedMode: themeController.themeMode.value,
                          onSelected: themeController.setThemeMode,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                Obx(
                  () => ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(LocaleKeys.language.tr),
                    subtitle: Wrap(
                      spacing: 8,
                      children: LocaleConfig.supportedLocales.map((locale) {
                        final isSelected =
                            languageController.locale.value == locale;
                        final label = locale.languageCode == 'en'
                            ? LocaleKeys.english.tr
                            : LocaleKeys.khmer.tr;
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          onSelected: isSelected
                              ? null
                              : (_) => languageController.setLocale(locale),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeading(title: LocaleKeys.account.tr),
          Card(
            child: Column(
              children: [
                for (final action in SecurityAction.values)
                  ListTile(
                    leading: Icon(action.icon),
                    title: Text(action.title),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.to(() => AccountSecurityScreen(action: action)),
                  ),
              ],
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.logout,
                color: theme.colorScheme.error,
              ),
              title: Text(
                LocaleKeys.logout.tr,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: authController.logout,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.mode,
    required this.selectedMode,
    required this.onSelected,
  });

  final String label;
  final ThemeMode mode;
  final ThemeMode selectedMode;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selectedMode == mode,
      onSelected: selectedMode == mode ? null : (_) => onSelected(mode),
    );
  }
}
