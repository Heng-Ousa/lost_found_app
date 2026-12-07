import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/localization/locale_keys.dart';
import 'home_data.dart';

class HomeReportCard extends StatelessWidget {
  const HomeReportCard({super.key, required this.report});

  final HomeReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              report.initials,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.titleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    HomeStatusBadge(isFound: report.isFound),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  report.placeKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  report.timeKey.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeStatusBadge extends StatelessWidget {
  const HomeStatusBadge({super.key, required this.isFound});

  final bool isFound;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isFound ? theme.colorScheme.primary : const Color(0xFF171717),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        (isFound ? LocaleKeys.homeFound : LocaleKeys.homeLost).tr.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isFound ? theme.colorScheme.onPrimary : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 8,
          letterSpacing: 0.25,
        ),
      ),
    );
  }
}
