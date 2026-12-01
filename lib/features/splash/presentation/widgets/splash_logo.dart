import 'package:flutter/material.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.shopping_bag_rounded,
          size: 80,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text('Lost & Found', style: theme.textTheme.headlineMedium),
      ],
    );
  }
}
