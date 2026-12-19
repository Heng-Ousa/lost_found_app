import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/features/saved_item/views/saved_items_page.dart';

import '../../../core/localization/locale_keys.dart';
import '../../auth/domain/entities/user_entity.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.user,
    required this.onOpenSettings,
  });

  final UserEntity? user;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: const Icon(Icons.person, size: 36),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user?.name ?? '',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: const Text('Saved items'),
            subtitle: const Text('View your bookmarked reports'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Get.to(() => const SavedItemsPage());
            },
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(LocaleKeys.settings.tr),
            subtitle: Text(LocaleKeys.settingsSubtitle.tr),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenSettings,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          LocaleKeys.profileAccountTitle.tr,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(LocaleKeys.name.tr),
                subtitle: Text(user?.name ?? ''),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: Text(LocaleKeys.email.tr),
                subtitle: Text(user?.email ?? ''),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
