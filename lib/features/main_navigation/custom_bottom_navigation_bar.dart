import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/localization/locale_keys.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    this.onDestinationSelected,
    this.onActionPressed,
  });

  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final VoidCallback? onActionPressed;

  static const _destinations = [
    (
      label: LocaleKeys.home,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    (label: LocaleKeys.search, icon: Icons.search, selectedIcon: Icons.search),
    (
      label: LocaleKeys.chat,
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
    ),
    (
      label: LocaleKeys.profile,
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 2),
                child: Row(
                  children: [
                    for (var index = 0; index < 2; index++)
                      Expanded(child: _buildDestination(index, theme)),
                    const SizedBox(width: 72),
                    for (var index = 2; index < 4; index++)
                      Expanded(child: _buildDestination(index, theme)),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: Semantics(
                  label: LocaleKeys.create.tr,
                  button: true,
                  child: Material(
                    color: colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: colorScheme.surface, width: 4),
                    ),
                    elevation: 8,
                    shadowColor: colorScheme.primary.withValues(alpha: 0.4),
                    child: InkWell(
                      onTap: onActionPressed,
                      customBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SizedBox(
                        width: 62,
                        height: 62,
                        child: Icon(
                          Icons.add,
                          size: 30,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestination(int index, ThemeData theme) {
    final destination = _destinations[index];
    final isSelected = selectedIndex == index;
    final color = isSelected
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: () => onDestinationSelected?.call(index),
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? destination.selectedIcon : destination.icon,
                size: 21,
                color: color,
              ),
              const SizedBox(height: 4),
              Text(
                destination.label.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
